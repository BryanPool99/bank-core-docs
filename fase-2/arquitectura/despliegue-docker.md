# Diagrama de despliegue Docker

Estado real del despliegue y contenedores deseables segun el enunciado de la fase 2.

```mermaid
flowchart TB
    subgraph host["Host Windows"]
        subgraph docker["Docker Engine - red bank-network"]
            mongo["bank-mongodb<br/>imagen mongo:7.0<br/>127.0.0.1:27017"]
            volume[("Volumen<br/>bank-mongodb-data")]
        end

        subgraph local["Procesos locales - mvn spring-boot:run"]
            config["bank-config-server :8888"]
            eureka["bank-discovery-server :8761"]
            gw["bank-api-gateway :8080"]
            customer["customer-service :8081"]
            account["account-service :8082"]
            credit["credit-service :8083"]
            transaction["transaction-service :8084"]
        end

        subgraph pending["Contenedores deseables - pendientes"]
            pConfig["config-server<br/>Dockerfile pendiente"]
            pEureka["discovery-server<br/>Dockerfile pendiente"]
            pGw["api-gateway<br/>Dockerfile pendiente"]
            pCustomer["customer-service<br/>Dockerfile pendiente"]
            pAccount["account-service<br/>Dockerfile pendiente"]
            pCredit["credit-service<br/>Dockerfile pendiente"]
            pTransaction["transaction-service<br/>Dockerfile pendiente"]
        end
    end

    volume --- mongo
    customer -->|"mongodb://localhost:27017"| mongo
    account -->|"mongodb://localhost:27017"| mongo
    credit -->|"mongodb://localhost:27017"| mongo
    transaction -->|"mongodb://localhost:27017"| mongo

    customer -.->|"config"| config
    account -.->|"config"| config
    credit -.->|"config"| config
    transaction -.->|"config"| config

    customer -.->|"registro"| eureka
    account -.->|"registro"| eureka
    credit -.->|"registro"| eureka
    transaction -.->|"registro"| eureka
    gw -.->|"descubre"| eureka

    pending -.->|"falta Dockerfile y servicio en compose"| docker

    classDef implemented fill:#0f766e,color:#ffffff,stroke:#064e3b
    classDef optional fill:#fef3c7,color:#78350f,stroke:#b45309,stroke-dasharray: 5 5
    classDef dockerStyle fill:#1f6feb,color:#ffffff,stroke:#0b3d91
    class mongo,docker dockerStyle
    class config,eureka,gw,customer,account,credit,transaction implemented
    class pending,pConfig,pEureka,pGw,pCustomer,pAccount,pCredit,pTransaction optional
```

## Estado actual

| Componente | Estado | Evidencia |
|---|---|---|
| MongoDB | Contenedor Docker | `fase-1/bank-infra/docker-compose.yml` |
| Volumen `bank-mongodb-data` | Implementado | `docker-compose.yml` |
| Red `bank-network` | Implementada | `docker-compose.yml` |
| Config Server | Proceso local | `mvn spring-boot:run` |
| Eureka Server | Proceso local | `mvn spring-boot:run` |
| API Gateway | Proceso local | `mvn spring-boot:run` |
| Microservicios de negocio | Procesos locales | `mvn spring-boot:run` |
| Contenedor por microservicio | Deseable, pendiente | El enunciado lo marca como deseable |

## Nota

El enunciado de la fase 2 pide "cada microservicio en un contenedor independiente (deseable)". Hoy solo MongoDB esta contenedorizado. El diagrama separa claramente lo implementado de lo pendiente para no declarar como hecho algo que aun no existe.

El PNG se genera en [`png/despliegue-docker.png`](png/despliegue-docker.png).
