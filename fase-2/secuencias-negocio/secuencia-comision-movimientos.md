# Secuencia - comision por exceso de movimientos

Calculo de la comision de una cuenta cuando supera el numero de movimientos mensuales sin comision.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant TS as transaction-service 8084
    participant AS as account-service 8082
    participant DB as MongoDB db_transactions

    Client->>TS: POST /api/v1/transactions/deposit o /withdrawal
    TS->>TS: valida producto y monto
    TS->>AS: GET /api/v1/accounts/{productId}
    AS-->>TS: cuenta con tipo, saldo y limites
    TS->>TS: valida reglas de ahorro o plazo fijo
    TS->>DB: countCurrentMonthMovements(productId)
    DB-->>TS: movimientos del mes (depositos, retiros y transferencias)

    alt count < 20
        TS->>TS: comision = 0.00
    else count >= 20
        TS->>TS: comision = 2.00
    end

    TS->>TS: nuevo saldo = saldo +/- monto - comision

    alt Saldo resultante negativo
        TS-->>Client: 422 Unprocessable Entity
    else Saldo valido
        TS->>AS: PATCH /accounts/{id} con nuevo saldo
        AS-->>TS: 200 OK
        TS->>DB: save(transaction con commission)
        DB-->>TS: movimiento guardado
        TS-->>Client: 201 Created
    end

    alt Falla el guardado del movimiento
        DB--xTS: error
        TS->>AS: restaurar saldo anterior
        TS-->>Client: 500 Internal Server Error
    end
```

## Formula aplicada

| Movimiento | Saldo resultante |
|---|---|
| Deposito | `balance + amount - commission` |
| Retiro | `balance - amount - commission` |

## Reglas de movimiento

| Tipo de cuenta | Regla |
|---|---|
| `SAVINGS` | Limite mensual `monthlyMovementLimit`; al alcanzarlo responde `422` |
| `CHECKING` | Sin limite mensual |
| `FIXED_TERM` | Solo el dia `allowedDayOfMonth` y un maximo de un movimiento al mes |

## Datos de configuracion

```yaml
transaction:
  policy:
    free-movements-per-month: ${FREE_MOVEMENTS_PER_MONTH:20}
    commission-per-excess-movement: ${COMMISSION_PER_EXCESS_MOVEMENT:2.00}
```

## Detalle importante

El conteo mensual incluye:

- `DEPOSIT`
- `WITHDRAWAL`
- `TRANSFER_IN`
- `TRANSFER_OUT`

No incluye pagos de credito ni consumos de tarjeta, porque pertenecen a la categoria `CREDIT`.

El PNG se genera en [`png/secuencia-comision-movimientos.png`](png/secuencia-comision-movimientos.png).
