# Estados del circuit breaker

Estados de Resilience4j para las llamadas entre microservicios.

```mermaid
stateDiagram-v2
    [*] --> CLOSED

    CLOSED --> OPEN: tasa de fallos >= umbral
    OPEN --> HALF_OPEN: espera configurada cumplida
    HALF_OPEN --> CLOSED: llamadas de prueba exitosas
    HALF_OPEN --> OPEN: fallo en llamada de prueba

    note right of CLOSED
        Estado normal.
        Las llamadas pasan al servicio remoto.
        Cada llamada tiene timeout de 2 s.
    end note

    note right of OPEN
        Fallo rapido.
        No se llama al servicio remoto.
        Se devuelve 503 al cliente.
    end note

    note right of HALF_OPEN
        Se permiten pocas llamadas de prueba.
        Si fallan, vuelve a OPEN.
    end note
```

## Significado de cada estado

| Estado | Comportamiento |
|---|---|
| `CLOSED` | Las llamadas se ejecutan normalmente. Se acumulan metricas de exito y fallo. |
| `OPEN` | Las llamadas fallan inmediatamente sin invocar al servicio remoto. Se devuelve `503`. |
| `HALF_OPEN` | Se permiten llamadas de prueba para decidir si el servicio se recupero. |

## Configuracion usada

El codigo crea el circuit breaker con la configuracion por defecto de Resilience4j:

```java
CircuitBreaker circuitBreaker = CircuitBreaker.ofDefaults("transaction-account-service");
```

Y aplica el timeout explicito de 2 segundos:

```java
.timeout(Duration.ofSeconds(2))
.transformDeferred(CircuitBreakerOperator.of(circuitBreaker))
```

## Recomendacion opcional

Si se quiere ajustar el comportamiento, se puede externalizar en `bank-config-repo`:

```yaml
resilience4j:
  circuitbreaker:
    instances:
      transaction-account-service:
        sliding-window-size: 10
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
        permitted-number-of-calls-in-half-open-state: 3
```

El PNG se genera en [`png/estados-circuit-breaker.png`](png/estados-circuit-breaker.png).
