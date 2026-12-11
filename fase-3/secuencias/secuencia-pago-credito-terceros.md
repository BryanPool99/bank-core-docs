# Secuencia: pago de credito de terceros desde una cuenta

`transaction-service` permite pagar cualquier producto de credito indicando una cuenta de origen distinta
del producto. El movimiento debita la cuenta del pagador, actualiza el credito y registra dos movimientos
correlacionados por `transferId`.

```mermaid
sequenceDiagram
    autonumber
    participant C as Cliente
    participant TS as transaction-service
    participant AS as account-service
    participant CS as credit-service
    participant DB as MongoDB<br/>db_transactions

    C->>TS: POST /api/v1/transactions/credit-payment<br/>{productId, amount, sourceAccountId, description}
    TS->>TS: valida monto > 0, sourceAccountId != productId
    TS->>CS: GET /credits/{productId}
    CS-->>TS: credito, outstandingDebt, availableBalance
    TS->>AS: GET /accounts/{sourceAccountId}
    AS-->>TS: cuenta y saldo
    TS->>TS: valida saldo >= monto + comision
    TS->>TS: valida monto <= outstandingDebt

    TS->>AS: PATCH /accounts/{sourceAccountId}<br/>saldo - (monto + comision)
    AS-->>TS: 200 OK
    TS->>CS: PATCH /credits/{productId}<br/>availableBalance + monto, outstandingDebt - monto
    CS-->>TS: 200 OK

    TS->>DB: save CREDIT_PAYMENT_DEBIT (ACCOUNT)<br/>transferId = paymentId
    TS->>DB: save CREDIT_PAYMENT (CREDIT)<br/>transferId = paymentId
    TS-->>C: 201 Created + movimiento

    alt falla la actualizacion del credito o el guardado
        TS->>AS: PATCH saldo original
        TS->>CS: PATCH availableBalance y outstandingDebt originales
        TS->>DB: eliminar el debito si alcanzo a guardarse
        TS-->>C: error (sin dinero movido)
    end

    Note over TS: Los movimientos con transferId no se pueden<br/>actualizar ni eliminar de forma independiente.
```

## Reglas

- `sourceAccountId` es opcional en el contrato para conservar el pago tradicional contra el mismo producto.
- Cuando se informa, la cuenta y el credito deben ser productos distintos.
- La comision por exceso de movimientos se calcula sobre la cuenta de origen.
- Las dos piernas comparten `transferId` y quedan protegidas contra modificaciones individuales.
