# Componentes de un microservicio - arquitectura hexagonal

Vista de puertos y adaptadores usando `account-service` como ejemplo. Los demas servicios siguen la misma estructura.

```mermaid
flowchart LR
    subgraph input["Adaptadores de entrada"]
        controller["AccountController<br/>REST /api/v1/accounts"]
        handler["AccountExceptionHandler<br/>404 / 422 / 503"]
    end

    subgraph application["Capa de aplicacion"]
        usecase["AccountUseCase<br/>puerto de entrada"]
        service["AccountService<br/>casos de uso"]
        persistencePort["AccountPersistencePort<br/>puerto de salida"]
        customerPort["CustomerLookupPort<br/>puerto de salida"]
        creditPort["CreditLookupPort<br/>puerto de salida"]
    end

    subgraph domain["Dominio"]
        account["Account"]
        opening["AccountOpening"]
        update["AccountUpdate"]
        profile["CustomerProfile"]
        person["PersonInfo"]
    end

    subgraph output["Adaptadores de salida"]
        mongoAdapter["AccountPersistenceAdapter<br/>Spring Data MongoDB"]
        customerAdapter["CustomerWebClientAdapter<br/>WebClient + Resilience4j"]
        creditAdapter["CreditWebClientAdapter<br/>WebClient + Resilience4j"]
    end

    controller --> usecase
    handler -.-> controller
    usecase --> service
    service --> persistencePort
    service --> customerPort
    service --> creditPort
    service --> account
    service --> profile
    account --> opening
    account --> update
    account --> person
    persistencePort --> mongoAdapter
    customerPort --> customerAdapter
    creditPort --> creditAdapter

    classDef inputStyle fill:#1f6feb,color:#ffffff,stroke:#0b3d91
    classDef appStyle fill:#6e40c9,color:#ffffff,stroke:#3d1f7a
    classDef domainStyle fill:#0f766e,color:#ffffff,stroke:#064e3b
    classDef outputStyle fill:#b45309,color:#ffffff,stroke:#78350f
    class controller,handler inputStyle
    class usecase,service,persistencePort,customerPort,creditPort appStyle
    class account,opening,update,profile,person domainStyle
    class mongoAdapter,customerAdapter,creditAdapter outputStyle
```

## Regla de dependencia

Las dependencias apuntan hacia el dominio:

```
Infraestructura -> Aplicacion -> Dominio
```

- El dominio no conoce Spring, MongoDB ni HTTP.
- La aplicacion depende de puertos, no de adaptadores concretos.
- Los adaptadores implementan los puertos (`AccountPersistencePort`, `CustomerLookupPort`, `CreditLookupPort`).
- Las reglas de negocio viven en `Account`, `AccountOpening` y `AccountService`.

## Equivalencia en los demas servicios

| Servicio | Puerto de entrada | Puertos de salida |
|---|---|---|
| customer-service | `CustomerUseCase` | `CustomerPersistencePort` |
| account-service | `AccountUseCase` | `AccountPersistencePort`, `CustomerLookupPort`, `CreditLookupPort` |
| credit-service | `CreditUseCase` | `CreditPersistencePort`, `CustomerLookupPort` |
| transaction-service | `TransactionUseCase` | `TransactionPersistencePort`, `AccountProductPort`, `CreditProductPort` |

## Patrones aplicados

| Patron | Donde se ve |
|---|---|
| Arquitectura hexagonal / puertos y adaptadores | Separacion `application/port`, `infrastructure` y `domain` |
| Repository | `*MongoRepository` + `*PersistenceAdapter` |
| DTO y Mapper | Modelos generados por OpenAPI + `*RestMapper` y `*DocumentMapper` |
| Dependency Injection | Inyeccion por constructor con `@Service`, `@Component`, `@RequiredArgsConstructor` |
| Circuit Breaker | `CustomerWebClientAdapter` y `CreditWebClientAdapter` |

El PNG se genera en [`png/componentes-hexagonal.png`](png/componentes-hexagonal.png).
