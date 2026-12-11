# Secuencia: Yanki, carga y retiro contra la cuenta primaria

El wallet debe tener una tarjeta de debito y una cuenta primaria asociadas. La carga y el retiro se
procesan por Kafka contra esa cuenta; no hay llamadas REST entre `yanki-service` y `account-service`.

```mermaid
sequenceDiagram
    autonumber
    participant C as Cliente
    participant YS as yanki-service
    participant DBY as MongoDB<br/>db_yanki
    participant K1 as Kafka<br/>bank.yanki.wallet-funds
    participant AS as account-service
    participant DB2 as MongoDB<br/>db_accounts
    participant K2 as Kafka<br/>bank.yanki.wallet-funds-result

    C->>YS: PATCH /api/v1/wallets/{id}/associate-card<br/>{debitCardId, primaryAccountId}
    YS->>DBY: guarda debitCardId + primaryAccountId

    rect rgb(235, 245, 255)
    Note over C,K2: Carga (LOAD): la cuenta se debita y el wallet se acredita
    C->>YS: POST /api/v1/wallets/{id}/funds/load<br/>{requestId, amount}
    YS->>DBY: find wallet (requiere cuenta primaria)
    YS->>DBY: guarda WalletOperation PENDING<br/>id = requestId (idempotencia)
    YS->>K1: publish {requestId, walletId, accountId, operation=LOAD, amount}
    YS-->>C: 202 Accepted + requestId

    K1-->>AS: WalletFundsConsumer
    AS->>AS: busca requestId en processed_operations
    alt saldo suficiente
        AS->>DB2: debita la cuenta
        AS->>K2: publish {requestId, approved=true, balance}
    else saldo insuficiente o cuenta inexistente
        AS->>K2: publish {requestId, approved=false, reason}
    end

    K2-->>YS: WalletFundsResultConsumer
    alt approved
        YS->>DBY: wallet.balance + amount, operacion APPROVED
    else rejected
        YS->>DBY: operacion REJECTED (el wallet no cambia)
    end
    end

    rect rgb(245, 235, 255)
    Note over C,K2: Retiro (WITHDRAW): el wallet se debita y la cuenta se acredita
    C->>YS: POST /api/v1/wallets/{id}/funds/withdraw<br/>{requestId, amount}
    YS->>DBY: valida saldo y reserva: wallet.balance - amount<br/>guarda WalletOperation PENDING
    YS->>K1: publish {requestId, walletId, accountId, operation=WITHDRAW, amount}
    YS-->>C: 202 Accepted + requestId

    K1-->>AS: WalletFundsConsumer
    AS->>DB2: acredita la cuenta
    AS->>K2: publish {requestId, approved=true, balance}

    K2-->>YS: WalletFundsResultConsumer
    alt approved
        YS->>DBY: operacion APPROVED (la reserva se mantiene)
    else rejected
        YS->>DBY: reembolsa wallet.balance + amount, operacion REJECTED
    end
    end

    C->>YS: GET /api/v1/wallets/operations/{requestId}
    YS-->>C: PENDING / APPROVED / REJECTED + reason
```

## Reglas

- Solo se opera contra la cuenta primaria asociada; sin asociacion la solicitud responde `422`.
- `requestId` es la clave de idempotencia en `wallet_operations` y en `processed_operations` del banco.
- Repetir una solicitud con el mismo `requestId` devuelve la operacion original sin volver a publicar el evento.
- En un retiro los fondos se reservan al crear la solicitud; si la cuenta rechaza, se devuelven al wallet.
- En una carga el wallet solo se acredita cuando llega el resultado aprobado.
- Las transferencias wallet a wallet siguen usando el saldo interno del monedero.
