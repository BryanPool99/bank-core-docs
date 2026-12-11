# Secuencia: compra con tarjeta de debito

`debit-card-service` valida la tarjeta contra su proyeccion de deuda y de saldo, y publica la compra.
`account-service` aplica el cargo de forma idempotente y responde por Kafka con el resultado.

```mermaid
sequenceDiagram
    autonumber
    participant C as Cliente
    participant DS as debit-card-service
    participant DB as MongoDB<br/>db_debit_card
    participant K1 as Kafka<br/>bank.debit-card.purchase
    participant AS as account-service
    participant DB2 as MongoDB<br/>db_accounts
    participant K2 as Kafka<br/>bank.debit-card.purchase-result
    participant K3 as Kafka<br/>bank.account.balance-updated

    C->>DS: POST /api/v1/debit-cards/{id}/purchase<br/>{amount, merchant}
    DS->>DB: find card + movimientos
    DS->>DS: valida status ACTIVE, sin deuda vencida<br/>y saldo proyectado >= monto
    DS->>DB: guarda CardMovement PENDING
    DS->>K1: publish CardPurchaseEvent<br/>{movementId, cardId, accountId, customerId, amount, merchant}
    DS-->>C: 200 OK + movimiento PENDING

    K1-->>AS: DebitPurchaseConsumer
    AS->>AS: busca movementId en processed_operations
    alt ya procesado
        AS->>AS: reutiliza el resultado (idempotencia)
    else nuevo
        AS->>DB2: find account
        alt saldo insuficiente o cuenta inexistente
            AS->>AS: registra rechazo
        else saldo suficiente
            AS->>DB2: debita el monto
            AS->>K3: publish balance-updated
        end
    end
    AS->>K2: publish PurchaseResultEvent<br/>{movementId, approved, balance, reason}

    K2-->>DS: PurchaseResultConsumer
    DS->>DB: actualiza movimiento a APPROVED o REJECTED

    K3-->>DS: BalanceUpdatedConsumer
    DS->>DB: actualiza proyeccion de saldo de la cuenta
```

## Reglas

- El movimiento se crea `PENDING`; el navegador/cliente consulta `GET /debit-cards/{id}/movements`.
- La idempotencia del cargo se garantiza con `movementId` en `processed_operations`.
- `account-service` publica `balance-updated` despues de cada cambio de saldo.
- `debit-card-service` usa esa proyeccion para rechazar compras antes de enviar el evento.
