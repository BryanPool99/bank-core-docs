# Secuencia - transferencia entre cuentas

Transferencia entre cuentas del mismo cliente o hacia cuentas de terceros del mismo banco, con comision y compensacion ante fallos.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant TS as transaction-service 8084
    participant AS as account-service 8082
    participant DB as MongoDB db_transactions

    Client->>TS: POST /api/v1/transactions/transfer
    Note right of Client: sourceAccountId, destinationAccountId, amount
    TS->>TS: valida cuentas distintas y monto mayor que cero
    TS->>AS: GET /api/v1/accounts/{sourceAccountId}
    AS-->>TS: cuenta origen
    TS->>AS: GET /api/v1/accounts/{destinationAccountId}
    AS-->>TS: cuenta destino
    TS->>TS: valida reglas de movimiento en origen y destino
    TS->>DB: countCurrentMonthMovements(sourceAccountId)
    DB-->>TS: cantidad de movimientos del mes
    TS->>TS: calcula comision (0 o 2.00 si supera 20 movimientos)
    TS->>TS: valida saldo >= monto + comision

    alt Saldo suficiente
        TS->>AS: PATCH /accounts/{source} saldo - (monto + comision)
        AS-->>TS: 200 OK
        TS->>AS: PATCH /accounts/{destination} saldo + monto
        AS-->>TS: 200 OK
        TS->>DB: save(TRANSFER_OUT)
        DB-->>TS: debito guardado
        TS->>DB: save(TRANSFER_IN)
        DB-->>TS: credito guardado
        TS-->>Client: 201 Created + TransferResult
    else Falla la actualizacion del destino
        AS--xTS: error
        TS->>AS: PATCH origen con saldo original
        TS->>AS: PATCH destino con saldo original
        TS-->>Client: 503 Service Unavailable
        Note over TS,AS: Se restauran ambos saldos (compensacion)
    else Falla el guardado del credito
        DB--xTS: error
        TS->>DB: deleteById(debito)
        TS->>AS: restaurar saldos de origen y destino
        TS-->>Client: 500 Internal Server Error
    else Saldo insuficiente o regla violada
        TS-->>Client: 422 Unprocessable Entity
    end
```

## Reglas aplicadas

| Regla | Implementacion |
|---|---|
| Cuentas distintas | `sourceAccountId != destinationAccountId` |
| Monto positivo | `amount > 0` |
| Cuenta origen y destino existentes | `accountProductPort.findById` |
| Limite mensual de ahorro | `validateAccountMovement` |
| Dia permitido de plazo fijo | `validateAccountMovement` |
| Comision por exceso | `commissionForMovement` |
| Saldo suficiente | `balance >= amount + commission` |
| Dos movimientos enlazados | `transferId` compartido entre `TRANSFER_OUT` y `TRANSFER_IN` |
| Compensacion | Restauracion de saldos y borrado del debito si falla el credito |

## Consideraciones

- La transferencia no valida que ambas cuentas pertenezcan al mismo cliente; permite terceros del mismo banco, como pide el enunciado.
- El conteo mensual incluye depositos, retiros y transferencias (`TRANSFER_IN` y `TRANSFER_OUT`).
- La comision se cobra solo al lado origen.
- Los registros de transferencia no se pueden editar ni borrar de forma independiente.

## Datos de configuracion

```yaml
transaction:
  policy:
    free-movements-per-month: 20
    commission-per-excess-movement: 2.00
```

El PNG se genera en [`png/secuencia-transferencia.png`](png/secuencia-transferencia.png).
