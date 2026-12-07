# Secuencia - reportes

Reporte general por producto en un intervalo de fechas y ultimos 10 movimientos de tarjetas.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant TS as transaction-service 8084
    participant AS as account-service 8082
    participant CS as credit-service 8083
    participant DB as MongoDB db_transactions

    rect rgb(235, 245, 255)
        Note over Client,DB: Reporte general por producto
        Client->>TS: GET /api/v1/transactions/product/{productId}/report
        Note right of Client: from y until en formato ISO-8601
        TS->>TS: valida productId y from < until
        TS->>DB: findByProductId(productId)
        DB-->>TS: todos los movimientos del producto
        TS->>TS: filtra el intervalo [from, until)
        opt El producto es una cuenta
            TS->>AS: GET /api/v1/accounts/{productId}
            AS-->>TS: saldo, apertura y customerSegment
            TS->>TS: calcula promedio diario ponderado
            TS->>TS: compara con minimo VIP si aplica
        end
        TS->>TS: totaliza creditos, debitos y comisiones
        TS->>TS: ordena movimientos del mas reciente al mas antiguo
        TS-->>Client: 200 OK + ProductReport
    end

    rect rgb(235, 255, 240)
        Note over Client,DB: Ultimos 10 movimientos de tarjeta
        Client->>TS: GET /transactions/cards/debit/{accountId}/recent
        TS->>AS: GET /api/v1/accounts/{accountId}
        AS-->>TS: cuenta valida
        TS->>DB: findByProductId(accountId)
        DB-->>TS: movimientos
        TS->>TS: ordena desc y limita a 10
        TS-->>Client: 200 OK + Lista

        Client->>TS: GET /transactions/cards/credit/{creditCardId}/recent
        TS->>CS: GET /api/v1/credits/{creditCardId}
        CS-->>TS: credito con creditType
        TS->>TS: valida que sea CREDIT_CARD
        TS->>DB: findByProductId(creditCardId)
        DB-->>TS: movimientos
        TS->>TS: ordena desc y limita a 10
        TS-->>Client: 200 OK + Lista
    end

    alt Servicio remoto no disponible
        AS--xTS: timeout / error
        CS--xTS: timeout / error
        TS-->>Client: 503 Service Unavailable
    end
```

## Reporte general

`ProductReport` incluye:

| Campo | Descripcion |
|---|---|
| `productId` | Producto consultado |
| `from`, `until` | Intervalo semiabierto `[from, until)` |
| `transactions` | Movimientos ordenados del mas reciente al mas antiguo |
| `totalCredits` | Suma de depositos, transferencias entrantes y pagos de credito |
| `totalDebits` | Suma de retiros, transferencias salientes y consumos de tarjeta |
| `totalCommissions` | Suma de comisiones del intervalo |
| `averageDailyBalance` | Saldo promedio ponderado por tiempo (solo cuentas) |
| `minimumAverageDailyBalance` | Minimo VIP configurado (solo VIP) |
| `meetsVipAverageBalance` | Resultado de la comparacion VIP |

## Ultimos movimientos

| Endpoint | Validacion previa | Limite |
|---|---|---|
| `/transactions/cards/debit/{accountId}/recent` | La cuenta debe existir | 10 movimientos |
| `/transactions/cards/credit/{creditCardId}/recent` | El producto debe ser `CREDIT_CARD` | 10 movimientos |

## Nota sobre tarjeta de debito

El sistema no tiene una entidad separada de tarjeta de debito. Los movimientos de la tarjeta de debito se consultan a partir del `accountId` de la cuenta asociada.

## Calculo del promedio diario

1. Se parte de `openingBalance` y `openedAt`.
2. Se aplican los cambios de saldo de cada movimiento de cuenta.
3. Se pondera cada saldo por la cantidad de segundos que estuvo vigente.
4. Se divide entre la duracion total del intervalo.

El PNG se genera en [`png/secuencia-reportes.png`](png/secuencia-reportes.png).
