# Diagrama de clases de dominio - Fase 2

Modelo de dominio de los cuatro microservicios de negocio.

```mermaid
classDiagram
    direction LR

    class Customer {
        +String id
        +CustomerType customerType
        +CustomerSegment segment
        +DocumentType documentType
        +String documentNumber
        +String firstName
        +String lastName
        +String businessName
        +String email
        +String phone
        +apply(CustomerUpdate update) Customer
    }

    class CustomerType {
        <<enumeration>>
        PERSONAL
        BUSINESS
    }

    class CustomerSegment {
        <<enumeration>>
        STANDARD
        VIP
        PYME
    }

    class DocumentType {
        <<enumeration>>
        DNI
        CEX
        PASSPORT
        RUC
    }

    class Account {
        +String id
        +String customerId
        +String accountNumber
        +AccountType accountType
        +BigDecimal balance
        +BigDecimal maintenanceFee
        +Integer monthlyMovementLimit
        +Integer allowedDayOfMonth
        +List~PersonInfo~ holders
        +List~PersonInfo~ authorizedSigners
        +CustomerSegment customerSegment
        +BigDecimal openingBalance
        +Instant openedAt
        +open(AccountOpening opening, String accountNumber, CustomerSegment segment) Account
        +apply(AccountUpdate update) Account
    }

    class AccountType {
        <<enumeration>>
        SAVINGS
        CHECKING
        FIXED_TERM
    }

    class PersonInfo {
        +String fullName
        +String documentNumber
    }

    class CustomerProfile {
        +String id
        +CustomerType customerType
        +CustomerSegment segment
    }

    class Credit {
        +String id
        +String customerId
        +CreditType creditType
        +BigDecimal creditLimit
        +BigDecimal availableBalance
        +BigDecimal outstandingDebt
        +String cardNumber
        +open(CreditOpening opening, String id) Credit
        +apply(CreditUpdate update) Credit
    }

    class CreditType {
        <<enumeration>>
        PERSONAL
        BUSINESS
        CREDIT_CARD
    }

    class Transaction {
        +String id
        +String productId
        +ProductCategory productCategory
        +TransactionType transactionType
        +BigDecimal amount
        +String description
        +Instant transactionDate
        +BigDecimal commission
        +String transferId
        +apply(TransactionUpdate update) Transaction
    }

    class ProductCategory {
        <<enumeration>>
        ACCOUNT
        CREDIT
    }

    class TransactionType {
        <<enumeration>>
        DEPOSIT
        WITHDRAWAL
        TRANSFER_IN
        TRANSFER_OUT
        CREDIT_PAYMENT
        CARD_CONSUMPTION
    }

    class TransferCommand {
        +String sourceAccountId
        +String destinationAccountId
        +BigDecimal amount
        +String description
    }

    class TransferResult {
        +String transferId
        +Transaction debit
        +Transaction credit
        +BigDecimal commission
    }

    class ProductReport {
        +String productId
        +Instant from
        +Instant until
        +List~Transaction~ transactions
        +BigDecimal totalCredits
        +BigDecimal totalDebits
        +BigDecimal totalCommissions
        +BigDecimal averageDailyBalance
        +BigDecimal minimumAverageDailyBalance
        +Boolean meetsVipAverageBalance
    }

    Customer --> CustomerType
    Customer --> CustomerSegment
    Customer --> DocumentType

    Account --> AccountType
    Account --> CustomerSegment
    Account "1" *-- "*" PersonInfo : holders
    Account "1" *-- "*" PersonInfo : authorizedSigners

    Credit --> CreditType

    Transaction --> ProductCategory
    Transaction --> TransactionType

    TransferResult *-- "2" Transaction : debit / credit
    ProductReport *-- "*" Transaction : movimientos

    Customer "1" --> "*" Account : customerId
    Customer "1" --> "*" Credit : customerId
    Account "1" --> "*" Transaction : productId
    Credit "1" --> "*" Transaction : productId
    CustomerProfile ..> Customer : datos minimos

    note for Customer "El perfil VIP solo aplica a PERSONAL y PYME solo a BUSINESS"
    note for Account "Las referencias a Customer son por ID; no hay relacion JPA entre servicios"
    note for Transaction "TRANSFER_IN y TRANSFER_OUT comparten transferId"
```

## Reglas de negocio representadas

| Regla | Clase / campo |
|---|---|
| Cliente personal o empresarial | `CustomerType` |
| Perfil VIP o PYME | `CustomerSegment` |
| Un credito personal por cliente | `CreditService` + `CreditType.PERSONAL` |
| Varios creditos empresariales | `CreditType.BUSINESS` |
| Tarjeta de credito | `CreditType.CREDIT_CARD` + `cardNumber` |
| Cuenta de ahorro, corriente o plazo fijo | `AccountType` |
| Limite mensual de movimientos | `Account.monthlyMovementLimit` |
| Dia unico de operacion en plazo fijo | `Account.allowedDayOfMonth` |
| Titulares y firmantes de cuenta empresarial | `Account.holders` y `Account.authorizedSigners` |
| Comision por exceso de movimientos | `Transaction.commission` |
| Transferencia con dos lados enlazados | `TransferResult` + `Transaction.transferId` |
| Reporte con promedio diario VIP | `ProductReport.averageDailyBalance` |

## Nota sobre los paquetes

Cada microservicio tiene su propio paquete `domain`:

- `com.bank.customer.domain`
- `com.bank.account.domain`
- `com.bank.credit.domain`
- `com.bank.transaction.domain`

No se comparten clases entre servicios. Las referencias son por identificador.

El PNG se genera en [`png/clases-dominio.png`](png/clases-dominio.png).
