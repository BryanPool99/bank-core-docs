# Secuencias de Fase 3

Diagramas de las funcionalidades incorporadas en la Fase 3. Estan escritos en Mermaid para que se puedan
visualizar directamente en GitHub y editar en cualquier editor con soporte Mermaid.

| Flujo | Archivo |
|---|---|
| Deteccion de deuda vencida y bloqueo de productos | [`secuencia-sobredeuda.md`](secuencia-sobredeuda.md) |
| Pago de credito de terceros desde una cuenta | [`secuencia-pago-credito-terceros.md`](secuencia-pago-credito-terceros.md) |
| Compra con tarjeta de debito | [`secuencia-compra-tarjeta-debito.md`](secuencia-compra-tarjeta-debito.md) |
| Yanki: carga y retiro contra la cuenta primaria | [`secuencia-yanki-carga-retiro.md`](secuencia-yanki-carga-retiro.md) |

## Topicos Kafka de Fase 3

| Topico | Productor | Consumidor | Uso |
|---|---|---|---|
| `bank.credit.overdue-debt` | `credit-service` | `account-service`, `debit-card-service` | Transiciones `DETECTED` / `CLEARED` de deuda vencida |
| `bank.account.balance-updated` | `account-service` | `debit-card-service` | Proyeccion local del saldo de la cuenta |
| `bank.debit-card.purchase` | `debit-card-service` | `account-service` | Solicitud de cargo por compra |
| `bank.debit-card.purchase-result` | `account-service` | `debit-card-service` | Resultado del cargo (`APPROVED` / `REJECTED`) |
| `bank.yanki.wallet-funds` | `yanki-service` | `account-service` | Solicitud `LOAD` / `WITHDRAW` contra la cuenta primaria |
| `bank.yanki.wallet-funds-result` | `account-service` | `yanki-service` | Resultado del movimiento de fondos |
| `bank.yanki.transfer` | `yanki-service` | - | Transferencia wallet a wallet (evento de dominio) |
| `bank.auth.user-created` | `auth-service` | - | Usuario creado en el servicio de autenticacion |

Los servicios nuevos (`auth-service`, `debit-card-service`, `yanki-service`) no se llaman por REST entre si:
toda la integracion asincrona pasa por Kafka. Los servicios existentes conservan sus llamadas REST.
