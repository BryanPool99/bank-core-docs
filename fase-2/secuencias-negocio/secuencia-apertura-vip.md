# Secuencia - apertura de cuenta VIP

Un cliente personal con perfil VIP solo puede abrir una cuenta de ahorro y debe tener una tarjeta de credito vigente.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant AC as account-service 8082
    participant CS as customer-service 8081
    participant CR as credit-service 8083
    participant DB as MongoDB db_accounts

    Client->>AC: POST /api/v1/accounts
    Note right of Client: customerId, accountType=SAVINGS, balance
    AC->>CS: GET /api/v1/customers/{customerId}
    CS-->>AC: customerType=PERSONAL, segment=VIP
    AC->>AC: valida perfil VIP => solo SAVINGS
    AC->>CR: GET /api/v1/credits/customer/{customerId}
    CR-->>AC: lista de creditos del cliente
    AC->>AC: verifica que exista CREDIT_CARD

    alt Tiene tarjeta de credito
        AC->>AC: Account.open(...) con customerSegment=VIP
        AC->>DB: existsByCustomerIdAndAccountType(PERSONAL, SAVINGS)
        DB-->>AC: no existe cuenta previa
        AC->>DB: save(account)
        DB-->>AC: cuenta persistida
        AC-->>Client: 201 Created + AccountResponse
    else No tiene tarjeta de credito
        AC-->>Client: 422 Unprocessable Entity
        Note right of AC: "VIP and PYME accounts require an existing credit card"
    else credit-service no responde
        CR--xAC: timeout / error
        AC-->>Client: 503 Service Unavailable
    end

    Note over AC,CR: El promedio diario minimo VIP se evalua en el reporte mensual<br/>de transaction-service, no al abrir la cuenta.
```

## Reglas aplicadas

| Regla | Implementacion |
|---|---|
| VIP solo para cliente personal | `customerType == PERSONAL` y `segment == VIP` |
| VIP solo puede abrir ahorro | `if (segment == VIP && accountType != SAVINGS) -> 422` |
| Requiere tarjeta de credito | `creditLookupPort.hasCreditCard(customerId)` |
| Una sola cuenta de ahorro por cliente personal | `existsByCustomerIdAndAccountType` |
| Sin comision de mantenimiento | `Account.open` fuerza `maintenanceFee = 0` para ahorro |
| Promedio diario minimo | Se calcula y compara en `ProductReport` |

## Datos relevantes

- Configuracion del promedio VIP: `transaction.policy.vip-minimum-average-daily-balance` (por defecto `500.00`).
- La cuenta se guarda con `customerSegment = VIP`, `openingBalance` y `openedAt`.
- Si el cliente ya tiene una cuenta de ahorro, la respuesta es `422`.

El PNG se genera en [`png/secuencia-apertura-vip.png`](png/secuencia-apertura-vip.png).
