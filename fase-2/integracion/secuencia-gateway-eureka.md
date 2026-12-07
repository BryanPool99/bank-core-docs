# Secuencia - peticion a traves del API Gateway y Eureka

Flujo de una consulta que entra por el Gateway y se resuelve mediante el registro de Eureka.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant GW as API Gateway 8080
    participant EU as Eureka 8761
    participant CS as customer-service 8081
    participant DB as MongoDB db_customers

    Client->>GW: GET /customer-service/api/v1/customers/{id}
    GW->>EU: GET /eureka/apps/CUSTOMER-SERVICE
    EU-->>GW: instancia 192.168.1.10:8081
    GW->>CS: GET /api/v1/customers/{id}
    CS->>DB: findById(id)
    DB-->>CS: documento del cliente
    CS-->>GW: 200 OK + JSON
    GW-->>Client: 200 OK + JSON

    alt Servicio sin instancias disponibles
        GW->>EU: consulta el registro
        EU-->>GW: sin instancias
        GW-->>Client: 503 Service Unavailable
    end

    Note over GW,EU: Discovery locator habilitado<br/>lower-case-service-id: true
```

## Como funciona

1. El cliente llama al Gateway con el prefijo del servicio: `/customer-service/...`.
2. El Gateway consulta Eureka para obtener una instancia disponible.
3. El Gateway elimina el prefijo y reenvia la peticion al servicio.
4. El servicio responde y el Gateway devuelve la respuesta al cliente.

## Configuracion relevante

```yaml
spring:
  cloud:
    gateway:
      server:
        webflux:
          discovery:
            locator:
              enabled: true
              lower-case-service-id: true
eureka:
  client:
    service-url:
      defaultZone: ${EUREKA_SERVER_URL:http://localhost:8761/eureka/}
```

## Ejemplos de rutas

| Ruta publica | Servicio destino | Ruta interna |
|---|---|---|
| `/customer-service/api/v1/customers` | customer-service | `/api/v1/customers` |
| `/account-service/api/v1/accounts` | account-service | `/api/v1/accounts` |
| `/credit-service/api/v1/credits` | credit-service | `/api/v1/credits` |
| `/transaction-service/api/v1/transactions` | transaction-service | `/api/v1/transactions` |

El PNG se genera en [`png/secuencia-gateway-eureka.png`](png/secuencia-gateway-eureka.png).
