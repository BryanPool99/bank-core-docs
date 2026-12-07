# Modelo de datos MongoDB

Cada microservicio tiene su propia base de datos. Las relaciones son referencias logicas por ID, no claves foraneas.

```mermaid
erDiagram
    CUSTOMERS {
        string _id PK
        string customerType
        string segment
        string documentType
        string documentNumber UK
        string firstName
        string lastName
        string businessName
        string email
        string phone
    }

    ACCOUNTS {
        string _id PK
        string customerId FK
        string accountNumber UK
        string accountType
        decimal balance
        decimal maintenanceFee
        int monthlyMovementLimit
        int allowedDayOfMonth
        string customerSegment
        decimal openingBalance
        datetime openedAt
    }

    CREDITS {
        string _id PK
        string customerId FK
        string creditType
        decimal creditLimit
        decimal availableBalance
        decimal outstandingDebt
        string cardNumber
    }

    TRANSACTIONS {
        string _id PK
        string productId FK
        string productCategory
        string transactionType
        decimal amount
        decimal commission
        string description
        string transferId
        datetime transactionDate
    }

    CUSTOMERS ||--o{ ACCOUNTS : "customerId referencia logica"
    CUSTOMERS ||--o{ CREDITS : "customerId referencia logica"
    ACCOUNTS ||--o{ TRANSACTIONS : "productId referencia logica"
    CREDITS ||--o{ TRANSACTIONS : "productId referencia logica"
```

## Bases y colecciones

| Base de datos | Servicio dueno | Coleccion | Indices |
|---|---|---|---|
| `db_customers` | customer-service | `customers` | `_id`, `documentNumber` unico |
| `db_accounts` | account-service | `accounts` | `_id`, `customerId`, `accountNumber` unico |
| `db_credits` | credit-service | `credits` | `_id`, `customerId` |
| `db_transactions` | transaction-service | `transactions` | `_id`, `productId`, `transactionDate` |

## Detalle de colecciones

### `db_customers.customers`

| Campo | Tipo | Notas |
|---|---|---|
| `_id` | string | Identificador generado |
| `customerType` | enum | `PERSONAL`, `BUSINESS` |
| `segment` | enum | `STANDARD`, `VIP`, `PYME` |
| `documentType` | enum | `DNI`, `CEX`, `PASSPORT`, `RUC` |
| `documentNumber` | string | Unico e indexado |
| `firstName`, `lastName` | string | Solo cliente personal |
| `businessName` | string | Solo cliente empresarial |
| `email`, `phone` | string | Datos de contacto |

### `db_accounts.accounts`

| Campo | Tipo | Notas |
|---|---|---|
| `_id` | string | Identificador generado |
| `customerId` | string | Referencia logica a `db_customers` |
| `accountNumber` | string | Unico e indexado |
| `accountType` | enum | `SAVINGS`, `CHECKING`, `FIXED_TERM` |
| `balance` | decimal | Saldo actual, nunca negativo |
| `maintenanceFee` | decimal | Comision de mantenimiento |
| `monthlyMovementLimit` | int | Solo cuentas de ahorro |
| `allowedDayOfMonth` | int | Solo cuentas a plazo fijo |
| `holders` | array | Personas titulares |
| `authorizedSigners` | array | Firmantes autorizados |
| `customerSegment` | enum | Perfil del cliente al abrir la cuenta |
| `openingBalance` | decimal | Saldo inicial |
| `openedAt` | datetime | Fecha de apertura |

### `db_credits.credits`

| Campo | Tipo | Notas |
|---|---|---|
| `_id` | string | Identificador generado |
| `customerId` | string | Referencia logica a `db_customers` |
| `creditType` | enum | `PERSONAL`, `BUSINESS`, `CREDIT_CARD` |
| `creditLimit` | decimal | Limite aprobado, mayor que cero |
| `availableBalance` | decimal | Credito disponible |
| `outstandingDebt` | decimal | Deuda actual |
| `cardNumber` | string | Solo para `CREDIT_CARD` |

Invariante: `availableBalance + outstandingDebt <= creditLimit`.

### `db_transactions.transactions`

| Campo | Tipo | Notas |
|---|---|---|
| `_id` | string | Identificador generado |
| `productId` | string | Referencia logica a cuenta o credito |
| `productCategory` | enum | `ACCOUNT`, `CREDIT` |
| `transactionType` | enum | Deposito, retiro, transferencia, pago o consumo |
| `amount` | decimal | Mayor que cero |
| `commission` | decimal | Comision aplicada al movimiento |
| `description` | string | Descripcion opcional |
| `transferId` | string | Une el debito y el credito de una transferencia |
| `transactionDate` | datetime | Indexado |

## Database per service

- Ningun servicio consulta la base de otro.
- Las consultas cruzadas se hacen por API REST y con circuit breaker.
- `transaction-service` guarda el `productId`, pero el saldo real vive en `account-service` o `credit-service`.
- La consistencia entre servicios se maneja con compensacion de saldos, no con transacciones distribuidas.

El PNG se genera en [`png/modelo-mongodb.png`](png/modelo-mongodb.png).
