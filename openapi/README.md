# Contratos OpenAPI

Contratos REST de los microservicios de negocio, sincronizados con el codigo de la fase 2.

## Fuente canonica

Cada microservicio genera su capa REST desde su propio contrato:

```
fase-1/<servicio>/src/main/resources/openapi/<servicio>-openapi.yml
```

Las copias de esta carpeta son una **copia de documentacion**. Si cambia un contrato en el microservicio, se sincroniza con:

```powershell
.\fase-1\bank-core-docs\tools\sync-openapi.ps1
```

Para verificar diferencias sin copiar:

```powershell
.\fase-1\bank-core-docs\tools\sync-openapi.ps1 -Check
```

## Contratos

| Servicio | Archivo | Puerto | Operaciones |
|---|---|---:|---|
| customer-service | `customer-service-openapi.yml` | 8081 | CRUD de clientes |
| account-service | `account-service-openapi.yml` | 8082 | CRUD de cuentas y consulta por cliente |
| credit-service | `credit-service-openapi.yml` | 8083 | CRUD de creditos y tarjetas |
| transaction-service | `transaction-service-openapi.yml` | 8084 | Movimientos, transferencias, reportes y tarjetas |

## Endpoints por servicio

### customer-service

| Metodo | Ruta | Operacion |
|---|---|---|
| POST | `/customers` | `createCustomer` |
| GET | `/customers` | `getAllCustomers` |
| GET | `/customers/{id}` | `getCustomerById` |
| PATCH | `/customers/{id}` | `patchCustomer` |
| DELETE | `/customers/{id}` | `deleteCustomer` |

### account-service

| Metodo | Ruta | Operacion |
|---|---|---|
| POST | `/accounts` | `createAccount` |
| GET | `/accounts` | `getAllAccounts` |
| GET | `/accounts/{id}` | `getAccountById` |
| GET | `/accounts/customer/{customerId}` | `getAccountsByCustomerId` |
| PATCH | `/accounts/{id}` | `patchAccount` |
| DELETE | `/accounts/{id}` | `deleteAccount` |

### credit-service

| Metodo | Ruta | Operacion |
|---|---|---|
| POST | `/credits` | `createCredit` |
| GET | `/credits` | `getAllCredits` |
| GET | `/credits/{id}` | `getCreditById` |
| GET | `/credits/customer/{customerId}` | `getCreditsByCustomerId` |
| PATCH | `/credits/{id}` | `patchCredit` |
| DELETE | `/credits/{id}` | `deleteCredit` |

### transaction-service

| Metodo | Ruta | Operacion |
|---|---|---|
| GET | `/transactions` | `getAllTransactions` |
| GET | `/transactions/{id}` | `getTransactionById` |
| PATCH | `/transactions/{id}` | `patchTransaction` |
| DELETE | `/transactions/{id}` | `deleteTransaction` |
| POST | `/transactions/deposit` | `createDeposit` |
| POST | `/transactions/withdrawal` | `createWithdrawal` |
| POST | `/transactions/credit-payment` | `createCreditPayment` |
| POST | `/transactions/card-consumption` | `createCardConsumption` |
| POST | `/transactions/transfer` | `createTransfer` |
| GET | `/transactions/product/{productId}` | `getTransactionsByProductId` |
| GET | `/transactions/product/{productId}/report` | `getProductReport` |
| GET | `/transactions/cards/debit/{accountId}/recent` | `getRecentDebitCardMovements` |
| GET | `/transactions/cards/credit/{creditCardId}/recent` | `getRecentCreditCardMovements` |

## Cambios de fase 2 reflejados en los contratos

| Servicio | Cambio |
|---|---|
| customer-service | Campo `profile` con `STANDARD`, `VIP` y `PYME` |
| account-service | `customerSegment`, `openingBalance`, `openedAt`, monto minimo de apertura `0`, respuestas `503` |
| credit-service | Respuestas `400` y `503`, validaciones de limite, saldo y deuda |
| transaction-service | `POST /transactions/transfer`, `GET .../report`, consultas de tarjetas, `TransferRequest`, `TransferResult`, `ProductReport`, `commission`, `transferId`, `TRANSFER_IN` y `TRANSFER_OUT` |

## Nota de nomenclatura

El mismo concepto aparece con dos nombres:

- `customer-service` lo expone como `profile`.
- `account-service` lo expone como `customerSegment`.

No rompe el contrato, pero conviene documentarlo. Si se unifica, el cambio debe hacerse en los contratos y en los mappers de ambos servicios.
