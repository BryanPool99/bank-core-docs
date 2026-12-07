# Secuencia - apertura de cuenta PYME

Un cliente empresarial con perfil PYME solo puede abrir una cuenta corriente, sin comision de mantenimiento y con tarjeta de credito vigente.

```mermaid
sequenceDiagram
    autonumber
    actor Client as Cliente / Postman
    participant AC as account-service 8082
    participant CS as customer-service 8081
    participant CR as credit-service 8083
    participant DB as MongoDB db_accounts

    Client->>AC: POST /api/v1/accounts
    Note right of Client: customerId, accountType=CHECKING, holders, balance
    AC->>CS: GET /api/v1/customers/{customerId}
    CS-->>AC: customerType=BUSINESS, segment=PYME
    AC->>AC: valida BUSINESS => solo CHECKING
    AC->>AC: valida al menos un titular
    AC->>AC: valida PYME => solo CHECKING
    AC->>AC: fuerza maintenanceFee = 0 para PYME
    AC->>CR: GET /api/v1/credits/customer/{customerId}
    CR-->>AC: lista de creditos del cliente
    AC->>AC: verifica que exista CREDIT_CARD

    alt Tiene tarjeta de credito
        AC->>AC: Account.open(...) con customerSegment=PYME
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
```

## Reglas aplicadas

| Regla | Implementacion |
|---|---|
| Cliente empresarial solo abre cuenta corriente | `if (customerType == BUSINESS && accountType != CHECKING) -> 422` |
| Cuenta empresarial requiere al menos un titular | `if (holders.isEmpty()) -> 422` |
| PYME solo puede abrir cuenta corriente | `if (segment == PYME && accountType != CHECKING) -> 422` |
| PYME sin comision de mantenimiento | `effectiveOpening` fuerza `maintenanceFee = 0` |
| Requiere tarjeta de credito | `creditLookupPort.hasCreditCard(customerId)` |
| Multiples cuentas corrientes permitidas | No se aplica la validacion de cuenta unica de clientes personales |

## Diferencia con VIP

| Aspecto | VIP | PYME |
|---|---|---|
| Tipo de cliente | `PERSONAL` | `BUSINESS` |
| Producto permitido | `SAVINGS` | `CHECKING` |
| Comision de mantenimiento | No aplica | Forzada a `0` |
| Titulares | Opcionales | Obligatorio al menos uno |
| Tarjeta de credito | Obligatoria | Obligatoria |
| Cuentas permitidas | Una de ahorro | Multiples corrientes |

El PNG se genera en [`png/secuencia-apertura-pyme.png`](png/secuencia-apertura-pyme.png).
