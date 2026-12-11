# Contratos OpenAPI

Contratos REST de los microservicios de negocio y de los servicios de Fase 3, sincronizados con el codigo de la fase 3.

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
| auth-service | `auth-service-openapi.yml` | 8085 | Login JWT, usuarios y catalogo de roles |
| debit-card-service | `debit-card-service-openapi.yml` | 8086 | Tarjetas de debito, compras, movimientos y bloqueo |
| yanki-service | `yanki-service-openapi.yml` | 8087 | Monedero, transferencias, asociacion, carga y retiro |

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

### auth-service

| Metodo | Ruta | Operacion |
|---|---|---|
| POST | `/auth/login` | `login` (devuelve `accessToken`) |
| GET | `/auth/me` | `getCurrentUser` |
| POST | `/users` | `createUser` |
| GET | `/users` | `getAllUsers` |
| GET | `/users/{id}` | `getUserById` |
| PATCH | `/users/{id}` | `updateUser` |
| DELETE | `/users/{id}` | `deleteUser` |
| GET | `/catalogs/roles` | `getRolesCatalog` |

### debit-card-service

| Metodo | Ruta | Operacion |
|---|---|---|
| POST | `/debit-cards` | `createDebitCard` |
| GET | `/debit-cards/{id}` | `getDebitCard` |
| GET | `/debit-cards/customer/{customerId}` | `getDebitCardsByCustomer` |
| POST | `/debit-cards/{id}/purchase` | `purchase` (movimiento `PENDING`) |
| GET | `/debit-cards/{id}/movements` | `getMovements` |
| PATCH | `/debit-cards/{id}/block` | `blockDebitCard` |
| GET | `/catalogs/statuses` | `getStatuses` |

### yanki-service

| Metodo | Ruta | Operacion |
|---|---|---|
| POST | `/wallets` | `registerWallet` |
| GET | `/wallets/phone/{phone}` | `getWalletByPhone` |
| PATCH | `/wallets/{id}/associate-card` | `associateDebitCard` |
| POST | `/wallets/transfers` | `transfer` |
| POST | `/wallets/{id}/funds/load` | `loadWalletFunds` (202 + `requestId`) |
| POST | `/wallets/{id}/funds/withdraw` | `withdrawWalletFunds` (202 + `requestId`) |
| GET | `/wallets/operations/{requestId}` | `getWalletOperation` |
| GET | `/catalogs/document-types` | `getDocumentTypes` |

## Cambios de fase 2 reflejados en los contratos

| Servicio | Cambio |
|---|---|
| customer-service | Campo `profile` con `STANDARD`, `VIP` y `PYME` |
| account-service | `customerSegment`, `openingBalance`, `openedAt`, monto minimo de apertura `0`, respuestas `503` |
| credit-service | Respuestas `400` y `503`, validaciones de limite, saldo y deuda |
| transaction-service | `POST /transactions/transfer`, `GET .../report`, consultas de tarjetas, `TransferRequest`, `TransferResult`, `ProductReport`, `commission`, `transferId`, `TRANSFER_IN` y `TRANSFER_OUT` |

## Cambios de fase 3 reflejados en los contratos

| Servicio | Cambio |
|---|---|
| account-service | Respuesta `422` al abrir cuentas con deuda vencida |
| credit-service | Ciclo `ACTIVE` / `OVERDUE` y deteccion programada de deuda vencida |
| transaction-service | `sourceAccountId` opcional en el pago de credito, tipo `CREDIT_PAYMENT_DEBIT` y movimientos vinculados por `transferId` |
| auth-service | Contrato nuevo: login JWT, usuarios y catalogo de roles |
| debit-card-service | Contrato nuevo: tarjetas, compras asincronas, movimientos, bloqueo y catalogo |
| yanki-service | Contrato nuevo: wallets, asociacion tarjeta/cuenta, transferencias, carga, retiro y consulta de operacion |

## Nota de nomenclatura

El mismo concepto aparece con dos nombres:

- `customer-service` lo expone como `profile`.
- `account-service` lo expone como `customerSegment`.

No rompe el contrato, pero conviene documentarlo. Si se unifica, el cambio debe hacerse en los contratos y en los mappers de ambos servicios.
