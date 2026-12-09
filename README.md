# bank-core-docs

Documentacion tecnica del sistema bancario: arquitectura, UML, secuencias, contratos OpenAPI y diagramas de la fase 2.

## Indice

### Fase 1

| Tipo | Ubicacion |
|---|---|
| Arquitectura general (Draw.io + PNG) | [`fase-1/arquitectura/`](fase-1/arquitectura/) |
| Diagrama de clases UML (Draw.io + PNG) | [`fase-1/uml/`](fase-1/uml/) |
| Secuencias por microservicio (Draw.io + PNG) | [`fase-1/secuencias/`](fase-1/secuencias/) |

- `customer-sequence`: registro de cliente.
- `account-sequence`: apertura de cuenta.
- `credit-sequence`: creditos y tarjetas.
- `transaction-sequence`: retiros y movimientos.

### Contratos OpenAPI

Los contratos sincronizados estan en [`openapi/`](openapi/). La fuente canonica es el contrato de cada microservicio:

```
<servicio>/src/main/resources/openapi/<servicio>-openapi.yml
```

Ver [`openapi/README.md`](openapi/README.md) para el detalle de endpoints y esquemas.

### Colecciones Postman

Las colecciones y environments para probar cada fase estan en [`postman/`](postman/):

| Fase | Coleccion | Environment | Requests |
|---|---|---|---:|
| Fase 1 | [`Bank-Fase1.postman_collection.json`](fase-1/postman/Bank-Fase1.postman_collection.json) | [`Bank-Fase1.postman_environment.json`](fase-1/postman/Bank-Fase1.postman_environment.json) | 95 |
| Fase 2 | [`Bank-Fase2.postman_collection.json`](fase-2/postman/Bank-Fase2.postman_collection.json) | [`Bank-Fase2.postman_environment.json`](fase-2/postman/Bank-Fase2.postman_environment.json) | 88 |
| Fase 3 | [`Bank-Fase3.postman_collection.json`](../../postman/Bank-Fase3.postman_collection.json) | [`Bank-Fase3.postman_environment.json`](../../postman/Bank-Fase3.postman_environment.json) | Flujos JWT, tarjeta y Yanki |

Ver [`postman/README.md`](postman/README.md) para el detalle de cobertura, ramas por fase y orden de ejecucion.

### Fase 2 (Draw.io + PNG)

Cada diagrama se entrega en formato editable (`.drawio`) y como imagen (`.png`), en las subcarpetas `drawio/` y `png/` de su categoria.

| Categoria | Diagrama | Draw.io | PNG |
|---|---|---|---|
| Arquitectura | Arquitectura general | [drawio](fase-2/arquitectura/drawio/arquitectura-general.drawio) | [png](fase-2/arquitectura/png/arquitectura-general.png) |
| Arquitectura | Componentes hexagonales | [drawio](fase-2/arquitectura/drawio/componentes-hexagonal.drawio) | [png](fase-2/arquitectura/png/componentes-hexagonal.png) |
| Integracion | Gateway + Eureka | [drawio](fase-2/integracion/drawio/secuencia-gateway-eureka.drawio) | [png](fase-2/integracion/png/secuencia-gateway-eureka.png) |
| Integracion | Registro en Eureka | [drawio](fase-2/integracion/drawio/secuencia-registro-eureka.drawio) | [png](fase-2/integracion/png/secuencia-registro-eureka.png) |
| Integracion | Circuit breaker en llamadas | [drawio](fase-2/integracion/drawio/secuencia-circuit-breaker.drawio) | [png](fase-2/integracion/png/secuencia-circuit-breaker.png) |
| Integracion | Estados del circuit breaker | [drawio](fase-2/integracion/drawio/estados-circuit-breaker.drawio) | [png](fase-2/integracion/png/estados-circuit-breaker.png) |
| Dominio | Clases de dominio | [drawio](fase-2/dominio/drawio/clases-dominio.drawio) | [png](fase-2/dominio/png/clases-dominio.png) |
| Datos | Modelo MongoDB | [drawio](fase-2/datos/drawio/modelo-mongodb.drawio) | [png](fase-2/datos/png/modelo-mongodb.png) |
| Negocio | Apertura de cuenta VIP | [drawio](fase-2/secuencias-negocio/drawio/secuencia-apertura-vip.drawio) | [png](fase-2/secuencias-negocio/png/secuencia-apertura-vip.png) |
| Negocio | Apertura de cuenta PYME | [drawio](fase-2/secuencias-negocio/drawio/secuencia-apertura-pyme.drawio) | [png](fase-2/secuencias-negocio/png/secuencia-apertura-pyme.png) |
| Negocio | Transferencia entre cuentas | [drawio](fase-2/secuencias-negocio/drawio/secuencia-transferencia.drawio) | [png](fase-2/secuencias-negocio/png/secuencia-transferencia.png) |
| Negocio | Comision por movimientos | [drawio](fase-2/secuencias-negocio/drawio/secuencia-comision-movimientos.drawio) | [png](fase-2/secuencias-negocio/png/secuencia-comision-movimientos.png) |
| Negocio | Reportes | [drawio](fase-2/secuencias-negocio/drawio/secuencia-reportes.drawio) | [png](fase-2/secuencias-negocio/png/secuencia-reportes.png) |

## Abrir los diagramas

- **`.drawio`**: abrir con [draw.io / diagrams.net](https://app.diagrams.net/) o con la extension **Draw.io Integration** de VS Code para editarlos.
- **`.png`**: usar directamente en la presentacion o en el informe.

## Sincronizacion de contratos OpenAPI

```powershell
# Copia los contratos desde cada microservicio hacia openapi/
.\fase-1\bank-core-docs\tools\sync-openapi.ps1

# Solo verifica diferencias, sin copiar
.\fase-1\bank-core-docs\tools\sync-openapi.ps1 -Check
```

## Trazabilidad de requerimientos de fase 2

| Requerimiento | Evidencia |
|---|---|
| Eureka y panel de control | `fase-2/bank-discovery-server`, diagramas de registro y arquitectura |
| API Gateway con Spring Cloud Gateway | `fase-2/bank-api-gateway`, secuencia Gateway + Eureka |
| Circuit breaker con Resilience4j y timeout de 2 s | Adaptadores `*WebClientAdapter`, secuencia y estados del circuit breaker |
| Checkstyle | Plugin `maven-checkstyle-plugin` en cada `pom.xml` |
| Pruebas unitarias | `src/test/java` de cada microservicio |
| JaCoCo | Plugin `jacoco-maven-plugin`, reportes en `target/site/jacoco` |
| Patrones de diseno | Arquitectura hexagonal, puertos/adaptadores, repositorio, DTO, mapper |
| Perfiles VIP y PYME | Diagramas de apertura VIP/PYME y clase `CustomerSegment` |
| Comision por exceso de movimientos | Secuencia de comision y configuracion `transaction.policy` |
| Transferencias | Endpoint `POST /transactions/transfer` y secuencia de transferencia |
| Reportes | Endpoint `GET /transactions/product/{productId}/report` y secuencia de reportes |

## Fase 3 - arquitectura y trazabilidad

La entrega de la Fase 3 mantiene los microservicios de negocio de las fases anteriores y agrega tres servicios independientes:

| Microservicio | Puerto | Persistencia | Comunicacion |
|---|---:|---|---|
| `bank-auth-service` | 8085 | `db_auth` | JWT, Redis y Kafka |
| `bank-debit-card-service` | 8086 | `db_debit_card` | Kafka y Redis |
| `bank-yanki-service` | 8087 | `db_yanki` | Kafka y Redis |

Diagrama editable: [`fase-3/arquitectura.drawio`](fase-3/arquitectura.drawio).

## Nota sobre la estructura

La fase 2 amplia los microservicios de negocio creados en la fase 1. Por eso:

- El codigo de negocio actualizado (VIP/PYME, comisiones, transferencias, reportes) vive en `fase-1/`.
- Los microservicios nuevos de infraestructura (Eureka y Gateway) se entregan en `fase-2/`.
- Los diagramas de fase 2 se entregan en `.drawio` (editable) y `.png` (imagen).
- `_legacy/` contiene copias antiguas y respaldos; no forma parte del entregable.
