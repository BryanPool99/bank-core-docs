# Secuencia - registro y descubrimiento en Eureka

Ciclo de vida de una instancia: configuracion, registro, heartbeat y consulta por parte del Gateway.

```mermaid
sequenceDiagram
    autonumber
    participant S as Microservicio
    participant C as Config Server 8888
    participant E as Eureka 8761
    participant G as API Gateway 8080

    S->>C: GET /{service}/{profile}
    C-->>S: application.yml externalizado
    S->>E: POST /eureka/apps/{APP}
    E-->>S: 204 No Content
    Note over S,E: La instancia queda disponible para el Gateway

    loop Cada 30 segundos
        S->>E: PUT /eureka/apps/{APP}/{instanceId}
        E-->>S: 200 OK
    end

    G->>E: GET /eureka/apps
    E-->>G: registro de instancias activas
    G->>G: actualiza su cache local

    alt Sin heartbeat dentro del lease
        E->>E: expira la instancia
        G->>E: nueva consulta
        E-->>G: instancia fuera del registro
    end

    S->>E: DELETE /eureka/apps/{APP}/{instanceId}
    E-->>S: 200 OK
    Note over S,E: Apagado ordenado del servicio
```

## Elementos del registro

| Elemento | Valor |
|---|---|
| Aplicacion | `bank-discovery-server` |
| Panel de control | `http://localhost:8761` |
| Zona de registro | `http://localhost:8761/eureka/` |
| IDs de servicio | `customer-service`, `account-service`, `credit-service`, `transaction-service` |
| Renovacion | Heartbeat periodico de Eureka Client |

## Configuracion del servidor

```yaml
server:
  port: ${DISCOVERY_SERVER_PORT:8761}
spring:
  application:
    name: bank-discovery-server
eureka:
  client:
    register-with-eureka: false
    fetch-registry: false
```

## Configuracion de los clientes

```yaml
eureka:
  client:
    service-url:
      defaultZone: ${EUREKA_SERVER_URL:http://localhost:8761/eureka/}
  instance:
    prefer-ip-address: true
```

El PNG se genera en [`png/secuencia-registro-eureka.png`](png/secuencia-registro-eureka.png).
