# Secuencia: deteccion de deuda vencida y bloqueo de productos

`credit-service` es la fuente de verdad del estado de los creditos. Un scheduler reconcilia periodicamente
(cada 60 s, con 15 s de retraso inicial) y publica un evento solo cuando un credito cambia de estado.
`account-service` y `debit-card-service` mantienen una proyeccion local para no consultar `credit-service`
en cada operacion.

```mermaid
sequenceDiagram
    autonumber
    participant SCH as Scheduler<br/>credit-service
    participant CS as CreditService
    participant DB as MongoDB<br/>db_credits
    participant K as Kafka<br/>bank.credit.overdue-debt
    participant AS as account-service
    participant ADP as Proyeccion<br/>overdue_debt_projection
    participant DS as debit-card-service
    participant DDP as Proyeccion + tarjetas

    SCH->>CS: reconcileOverdueDebts()
    CS->>DB: find credits
    DB-->>CS: creditos con dueDate y outstandingDebt
    loop cada credito
        CS->>CS: isOverdue(today)
        alt ACTIVE -> OVERDUE
            CS->>DB: save(status=OVERDUE)
            CS->>K: publish DETECTED<br/>{eventId, customerId, creditId, outstandingDebt, dueDate, reason}
        else OVERDUE -> ACTIVE (deuda pagada)
            CS->>DB: save(status=ACTIVE)
            CS->>K: publish CLEARED
        end
    end

    K-->>AS: OverdueDebtConsumer
    AS->>ADP: markOverdue(customerId, creditId, reason)
    Note over AS: createAccount valida isOverdue(customerId)<br/>y responde 422 si hay deuda vencida

    K-->>DS: OverdueDebtConsumer
    DS->>DDP: markOverdue + bloquear tarjetas del cliente
    Note over DS: create y purchase rechazan la operacion<br/>mientras la proyeccion indique deuda vencida

    K-->>AS: CLEARED
    AS->>ADP: clearOverdue(customerId, creditId)
    K-->>DS: CLEARED
    DS->>DDP: clearOverdue + reactivar tarjetas si ya no hay deuda
```

## Reglas

- El evento se publica solo en transiciones, no en cada barrido.
- `credit-service` sigue bloqueando la apertura de nuevos creditos con deuda vencida.
- `account-service` bloquea la apertura de cuentas.
- `debit-card-service` bloquea la emision de tarjetas, la compra y cambia las tarjetas existentes a `BLOCKED`.
- Al recibir `CLEARED` se reactivan las tarjetas solo si el cliente ya no tiene otra deuda vencida.
