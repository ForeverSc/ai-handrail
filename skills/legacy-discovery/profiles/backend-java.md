# Profile: Java Backend Project

## Detection Signals

Match when **any** of the following are present:

- `pom.xml` or `build.gradle` / `build.gradle.kts` exists
- Project has `src/main/java/`, `src/test/java/`
- Configuration: `application.yml`, `application.properties`, `web.xml`
- Entry points: class with `@SpringBootApplication`, `public static void main`

## Reconnaissance Checklist

In addition to the base reconnaissance (Step 2), investigate:

### Framework & Runtime

- [ ] Java version: specified in `pom.xml`, `build.gradle`, `Dockerfile`, `.java-version`
- [ ] Framework: Spring Boot (version!) / Spring MVC / Quarkus / Micronaut / Jakarta EE / legacy J2EE
- [ ] Build tool: Maven / Gradle (Groovy vs Kotlin DSL) — wrapper version
- [ ] Application server: embedded (Spring Boot) / Tomcat / Jetty / WildFly / WebSphere
- [ ] Dependency injection: Spring DI / CDI / Guice / manual

### Architecture & Patterns

- [ ] Architecture pattern: layered (Controller-Service-Repository) / hexagonal / DDD / monolith / microservice
- [ ] Module structure: single module / multi-module Maven/Gradle project
- [ ] Package organization: by layer (`controller/`, `service/`, `repository/`) or by feature (`user/`, `order/`)
- [ ] API style: REST (Spring MVC / JAX-RS) / GraphQL / gRPC / SOAP (legacy)
- [ ] API documentation: Swagger/OpenAPI (springdoc / springfox) / none

### Data Layer

- [ ] Primary database: PostgreSQL / MySQL / Oracle / SQL Server / H2 (test)
- [ ] ORM: Hibernate / JPA / MyBatis / jOOQ / JDBC Template — version
- [ ] Migration: Flyway / Liquibase / manual SQL scripts / none
- [ ] Connection pool: HikariCP / Tomcat pool / DBCP — configuration
- [ ] Caching: Spring Cache / Ehcache / Redis (Jedis/Lettuce) / Caffeine
- [ ] Transaction management: `@Transactional` scope, propagation, isolation levels

### Authentication & Security

- [ ] Security framework: Spring Security (version!) / Apache Shiro / custom filters
- [ ] Auth mechanism: JWT / session-based / OAuth2 / SAML / LDAP
- [ ] Security filter chain: order, custom filters, CORS configuration
- [ ] Authorization model: role-based (`@PreAuthorize`) / method-level / URL-based

### Messaging & Async

- [ ] Message broker: Kafka (Spring Kafka) / RabbitMQ (Spring AMQP) / ActiveMQ / JMS
- [ ] Async processing: `@Async` / CompletableFuture / reactive (WebFlux) / thread pools
- [ ] Scheduled tasks: `@Scheduled` / Quartz / Spring Batch
- [ ] Event handling: Spring Events / domain events / custom event bus

### Observability

- [ ] Logging: SLF4J + Logback / Log4j2 / JUL — configuration
- [ ] Metrics: Micrometer / Prometheus / Actuator endpoints
- [ ] Tracing: Spring Cloud Sleuth / OpenTelemetry / Zipkin
- [ ] Health checks: Spring Actuator / custom endpoints

### Testing Infrastructure

- [ ] Test framework: JUnit 4 / JUnit 5 / TestNG
- [ ] Mocking: Mockito / PowerMock / WireMock
- [ ] Integration testing: `@SpringBootTest` / Testcontainers / embedded DB
- [ ] API testing: MockMvc / RestAssured / WebTestClient
- [ ] Test coverage: JaCoCo / Cobertura — coverage gate in CI?

### Deployment

- [ ] Container: Dockerfile exists? multi-stage build? base image?
- [ ] Artifact: JAR (fat JAR / thin JAR) / WAR / native image (GraalVM)
- [ ] Configuration management: Spring Cloud Config / Consul / environment variables
- [ ] Profiles: Spring Profiles (`dev`, `staging`, `prod`) — how managed?

## Critical Path Patterns

For Java backend projects, P0 critical paths typically include:

- **Request lifecycle**: filter chain → controller → service → repository → response → exception handler
- **Transaction boundaries**: where `@Transactional` starts/ends, nested transaction behavior
- **Authentication flow**: security filter → authentication provider → user details → session/token
- **Core business operations**: domain entity CRUD, business rule validation, cross-service calls
- **Integration points**: external API clients, message producers/consumers, file processing

## Risk Assessment Focus

| Factor | What to look for |
|--------|-----------------|
| **Spring version gap** | Spring Boot 1.x/2.x → 3.x migration (Jakarta namespace), Java EE → Jakarta EE |
| **God services** | Service classes with 50+ methods, circular service dependencies |
| **Transaction leaks** | Missing `@Transactional`, wrong propagation, lazy loading outside session |
| **XML config** | Legacy XML-based Spring configuration mixed with annotations |
| **Classpath conflicts** | Dependency version conflicts, shade/relocate issues, split packages |
| **Thread safety** | Shared mutable state in singletons, incorrect scope annotations |
| **N+1 queries** | Lazy loading patterns, missing fetch joins, unoptimized queries |

## Structural Analysis Tools

| Analysis | Recommended Tools |
|----------|------------------|
| Dependency graph | `jdeps`, Maven/Gradle dependency tree, ArchUnit |
| Architecture | ArchUnit tests, Structure101 |
| Dead code | IntelliJ inspections, SpotBugs, ProGuard analysis |
| Security | OWASP dependency-check, SpotBugs security plugin |
| Code quality | SonarQube / SonarLint, Checkstyle, PMD |
| Database analysis | Hibernate statistics, p6spy |

## Java-Specific Risk Labels

| Label | Meaning |
|-------|---------|
| `XML-CONFIG` | Legacy XML-based configuration, harder to trace and refactor |
| `TRANSACTION-RISK` | Complex transaction boundaries, potential data consistency issues |
| `CLASSPATH-CONFLICT` | Dependency version conflicts, split packages |
| `GOD-SERVICE` | Oversized service class, too many responsibilities |
| `LEGACY-SERVLET` | Legacy servlet/JSP code, pre-Spring Boot patterns |
