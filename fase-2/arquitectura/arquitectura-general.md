# Diagrama de arquitectura general - Fase 2

Vista de alto nivel con los microservicios de negocio, Eureka, Gateway, Config Server y una base MongoDB por servicio.

```mermaid
flowchart LR
    client["Cliente / Postman"]

    subgraph edge["Borde"]
        gw["API Gateway<br/>Spring Cloud Gateway :8080"]
    end

    subgraph platform["Plataforma"]
        eureka["Eureka Server :8761"]
        config["Config Server :8888"]
        repo["Config Repo<br/>GitHub"]
    end

    subgraph business["Microservicios de negocio"]
        customer["customer-service :8081"]
        account["account-service :8082"]
        credit["credit-service :8083"]
        transaction["transaction-service :8084"]
    end

    subgraph data["Persistencia - database per service"]
        mongo[("MongoDB :27017")]
        dbCustomers[("db_customers")]
        dbAccounts[("db_accounts")]
        dbCredits[("db_credits")]
        dbTransactions[("db_transactions")]
    end

    client -->|"HTTP /service-id/**"| gw
    gw -->|"descubre instancias"| eureka
    gw --> customer
    gw --> account
    gw --> credit
    gw --> transaction

    customer -.->|"registro + heartbeat"| eureka
    account -.->|"registro + heartbeat"| eureka
    credit -.->|"registro + heartbeat"| eureka
    transaction -.->|"registro + heartbeat"| eureka

    repo -->|"configuracion"| config
    config -.->|"config"| customer
    config -.->|"config"| account
    config -.->|"config"| credit
    config -.->|"config"| transaction

    account -->|"REST + Resilience4j<br/>timeout 2 s"| customer
    account -->|"REST + Resilience4j<br/>timeout 2 s"| credit
    credit -->|"REST + Resilience4j<br/>timeout 2 s"| customer
    transaction -->|"REST + Resilience4j<br/>timeout 2 s"| account
    transaction -->|"REST + Resilience4j<br/>timeout 2 s"| credit

    customer --> dbCustomers
    account --> dbAccounts
    credit --> dbCredits
    transaction --> dbTransactions
    dbCustomers --- mongo
    dbAccounts --- mongo
    dbCredits --- mongo
    dbTransactions --- mongo

    classDef edgeStyle fill:#1f6feb,color:#ffffff,stroke:#0b3d91,stroke-width:2px
    classDef platformStyle fill:#6e40c9,color:#ffffff,stroke:#3d1f7a
    classDef serviceStyle fill:#0f766e,color:#ffffff,stroke:#064e3b
    classDef dataStyle fill:#b45309,color:#ffffff,stroke:#78350f
    class gw edgeStyle
    class eureka,config,repo platformStyle
    class customer,account,credit,transaction serviceStyle
    class mongo,dbCustomers,dbAccounts,dbCredits,dbTransactions dataStyle
```

## Lectura del diagrama

- El cliente solo conoce el Gateway (`8080`). El Gateway resuelve el servicio destino mediante Eureka usando rutas `/{service-id}/**`.
- Cada servicio se registra en Eureka y obtiene su configuracion del Config Server.
- Las llamadas entre microservicios usan `WebClient` con load balancing y `Resilience4j` (timeout de 2 segundos).
- Cada servicio escribe solo en su propia base: `db_customers`, `db_accounts`, `db_credits` y `db_transactions`.
- No hay base de datos compartida: se cumple el patron database per service.

## Relaciones entre servicios

| Origen | Destino | Motivo |
|---|---|---|
| account-service | customer-service | Validar tipo y perfil del cliente al abrir una cuenta |
| account-service | credit-service | Verificar que el cliente VIP/PYME tenga tarjeta de credito |
| credit-service | customer-service | Validar tipo de cliente al crear un credito |
| transaction-service | account-service | Consultar y actualizar saldos de cuentas |
| transaction-service | credit-service | Consultar y actualizar saldos de creditos y tarjetas |

## Relacion con los PNG

El PNG se genera en [`png/arquitectura-general.png`](png/arquitectura-general.png).
