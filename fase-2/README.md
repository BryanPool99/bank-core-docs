# Fase 2 - Diagramas (Mermaid + PNG)

Diagramas de la fase 2 del proyecto bancario, escritos en Mermaid dentro de archivos `.md`. Cada diagrama tiene su PNG generado en la carpeta `png/` de su categoria.

## Indice de diagramas

| # | Categoria | Diagrama | Mermaid | PNG |
|---:|---|---|---|---|
| 1 | Arquitectura | Arquitectura general | [`arquitectura/arquitectura-general.md`](arquitectura/arquitectura-general.md) | [`png/arquitectura-general.png`](arquitectura/png/arquitectura-general.png) |
| 2 | Arquitectura | Despliegue Docker | [`arquitectura/despliegue-docker.md`](arquitectura/despliegue-docker.md) | [`png/despliegue-docker.png`](arquitectura/png/despliegue-docker.png) |
| 3 | Arquitectura | Componentes hexagonales | [`arquitectura/componentes-hexagonal.md`](arquitectura/componentes-hexagonal.md) | [`png/componentes-hexagonal.png`](arquitectura/png/componentes-hexagonal.png) |
| 4 | Integracion | Gateway + Eureka | [`integracion/secuencia-gateway-eureka.md`](integracion/secuencia-gateway-eureka.md) | [`png/secuencia-gateway-eureka.png`](integracion/png/secuencia-gateway-eureka.png) |
| 5 | Integracion | Registro en Eureka | [`integracion/secuencia-registro-eureka.md`](integracion/secuencia-registro-eureka.md) | [`png/secuencia-registro-eureka.png`](integracion/png/secuencia-registro-eureka.png) |
| 6 | Integracion | Circuit breaker en llamadas | [`integracion/secuencia-circuit-breaker.md`](integracion/secuencia-circuit-breaker.md) | [`png/secuencia-circuit-breaker.png`](integracion/png/secuencia-circuit-breaker.png) |
| 7 | Integracion | Estados del circuit breaker | [`integracion/estados-circuit-breaker.md`](integracion/estados-circuit-breaker.md) | [`png/estados-circuit-breaker.png`](integracion/png/estados-circuit-breaker.png) |
| 8 | Dominio | Clases de dominio | [`dominio/clases-dominio.md`](dominio/clases-dominio.md) | [`png/clases-dominio.png`](dominio/png/clases-dominio.png) |
| 9 | Datos | Modelo MongoDB | [`datos/modelo-mongodb.md`](datos/modelo-mongodb.md) | [`png/modelo-mongodb.png`](datos/png/modelo-mongodb.png) |
| 10 | Negocio | Apertura de cuenta VIP | [`secuencias-negocio/secuencia-apertura-vip.md`](secuencias-negocio/secuencia-apertura-vip.md) | [`png/secuencia-apertura-vip.png`](secuencias-negocio/png/secuencia-apertura-vip.png) |
| 11 | Negocio | Apertura de cuenta PYME | [`secuencias-negocio/secuencia-apertura-pyme.md`](secuencias-negocio/secuencia-apertura-pyme.md) | [`png/secuencia-apertura-pyme.png`](secuencias-negocio/png/secuencia-apertura-pyme.png) |
| 12 | Negocio | Transferencia entre cuentas | [`secuencias-negocio/secuencia-transferencia.md`](secuencias-negocio/secuencia-transferencia.md) | [`png/secuencia-transferencia.png`](secuencias-negocio/png/secuencia-transferencia.png) |
| 13 | Negocio | Comision por movimientos | [`secuencias-negocio/secuencia-comision-movimientos.md`](secuencias-negocio/secuencia-comision-movimientos.md) | [`png/secuencia-comision-movimientos.png`](secuencias-negocio/png/secuencia-comision-movimientos.png) |
| 14 | Negocio | Reportes | [`secuencias-negocio/secuencia-reportes.md`](secuencias-negocio/secuencia-reportes.md) | [`png/secuencia-reportes.png`](secuencias-negocio/png/secuencia-reportes.png) |

## Estructura de carpetas

```
fase-2/
├─ arquitectura/          Arquitectura general, despliegue y componentes
├─ integracion/           Gateway, Eureka y circuit breaker
├─ dominio/               Diagrama de clases del dominio
├─ datos/                 Modelo documental MongoDB
├─ secuencias-negocio/    Flujos de negocio (VIP, PYME, transferencia, comision, reportes)
└─ README.md              Este indice
```

Cada categoria genera su PNG en una subcarpeta `png/`.

## Generacion de PNG

Desde la raiz del repositorio:

```powershell
.\fase-1\bank-core-docs\tools\generate-png.ps1
```

El script recorre los `.md` de `fase-2/`, extrae el primer bloque ```` ```mermaid ```` de cada uno y genera un PNG con `@mermaid-js/mermaid-cli`. Usa el Chrome del equipo y, si no esta, cae en Edge.

## Visualizacion sin generar PNG

- **GitHub**: renderiza los bloques ```` ```mermaid ```` directamente.
- **VS Code**: extension `Markdown Preview Mermaid Support`.
- **Draw.io**: `Arrange` -> `Insert` -> `Advanced` -> `Mermaid`, pegar el bloque y exportar.

## Alcance de los diagramas

| Grupo | Que documenta |
|---|---|
| Arquitectura | Vista general de servicios, puertos, relaciones, despliegue real vs. deseable y estructura hexagonal |
| Integracion | Flujo de peticion por Gateway, ciclo de vida en Eureka y proteccion con Resilience4j |
| Dominio | Entidades, enums y relaciones de los cuatro microservicios de negocio |
| Datos | Bases, colecciones, campos e indices del modelo documental |
| Negocio | Reglas y flujos de VIP, PYME, transferencias, comisiones y reportes |

## Trazabilidad

La fase 2 amplia los microservicios de negocio de la fase 1. El codigo de negocio actualizado permanece en `fase-1/` (cada microservicio es un repositorio Git independiente) y los servicios nuevos de infraestructura (Eureka y Gateway) se entregan en `fase-2/`. Estos diagramas cubren ambos mundos.
