# Secuencia - llamada entre microservicios con circuit breaker

Ejemplo de un retiro: `transaction-service` consulta y actualiza `account-service`. La llamada esta protegida con Resilience4j y timeout de 2 segundos.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant TS as transaction-service 8084
    participant CB as Circuit Breaker<br/>transaction-account-service
    participant AS as account-service 8082
    participant DB as MongoDB db_transactions

    Client->>TS: POST /api/v1/transactions/withdrawal
    TS->>TS: valida monto y producto
    TS->>CB: findById(accountId)
    CB->>AS: GET /api/v1/accounts/{id}

    alt Respuesta dentro de 2 segundos
        AS-->>CB: 200 OK + cuenta
        CB-->>TS: cuenta
        TS->>TS: valida saldo, limite mensual y comision
        TS->>AS: PATCH /api/v1/accounts/{id} con nuevo saldo
        AS-->>TS: 200 OK
        TS->>DB: save(transaction)
        DB-->>TS: documento guardado
        TS-->>Client: 201 Created
    else Timeout, error 5xx o servicio caido
        AS--xCB: timeout / error de transporte
        CB->>CB: registra el fallo
        CB-->>TS: error de circuito o servicio no disponible
        TS-->>Client: 503 Service Unavailable
        Note over CB: Al superar el umbral, el circuito pasa a OPEN
    end
```

## Puntos clave

| Punto | Detalle |
|---|---|
| Timeout | `timeout(Duration.ofSeconds(2))` en cada llamada remota |
| Circuit breaker | `CircuitBreaker.ofDefaults("transaction-account-service")` |
| Operador reactivo | `CircuitBreakerOperator.of(circuitBreaker)` |
| Fallback | `AccountServiceUnavailableException` se traduce a HTTP `503` |
| Load balancing | `@LoadBalanced WebClient.Builder` + Eureka |
| Reintentos | No se reintenta automaticamente; se devuelve error controlado |

## Donde se aplica

| Servicio | Adaptador | Servicio remoto |
|---|---|---|
| account-service | `CustomerWebClientAdapter` | customer-service |
| account-service | `CreditWebClientAdapter` | credit-service |
| credit-service | `CustomerWebClientAdapter` | customer-service |
| transaction-service | `AccountServiceWebClientAdapter` | account-service |
| transaction-service | `CreditServiceWebClientAdapter` | credit-service |

## Por que no se reintenta

Reintentar automaticamente un debito o credito podria duplicar movimientos. Por eso el sistema falla rapido con `503` y deja la compensacion de saldos en los flujos que ya la implementan.

El PNG se genera en [`png/secuencia-circuit-breaker.png`](png/secuencia-circuit-breaker.png).
