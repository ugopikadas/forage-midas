# forage-midas (Midas Core scaffold)

This is a lightweight Spring Boot 3.2.5 scaffold targeting Java 17 for the Midas Core project.

Quick setup (Windows PowerShell):

1. Install Java 17 JDK and Maven and ensure they're on PATH.
2. Build and run tests:

```powershell
cd 'c:\Users\ugopi\TaskoneTest\forage-midas'
mvn -v
mvn test
```

3. Run the app:

```powershell
mvn spring-boot:run
```

Maven wrapper (no global Maven required)
-----------------
I added lightweight wrapper scripts `mvnw` and `mvnw.cmd` that prefer the project-local Maven installed by the `scripts\install-maven.ps1` script (directory `apache-maven-3.9.6`). Use the wrapper to run Maven without a global install:

```powershell
# Windows
.\mvnw.cmd test
.\mvnw.cmd spring-boot:run

# Unix-like
./mvnw test
```

Recommended: install Java 17 (Temurin) for parity with the project POM. The build worked with JDK 22, but using JDK 17 reduces risk of compatibility issues.

Pinned dependencies added to `pom.xml`:
- org.springframework.boot:spring-boot-starter-data-jpa:3.2.5
- org.springframework.boot:spring-boot-starter-web:3.2.5
- org.springframework.kafka:spring-kafka:3.1.4
- com.h2database:h2:2.2.224
- org.springframework.boot:spring-boot-starter-test:3.2.5 (test)
- org.springframework.kafka:spring-kafka-test:3.1.4 (test)
- org.testcontainers:kafka:1.19.1 (test)

Notes:
- Maven was not found in the environment when running the verification command. Install Maven to run the build.
- H2 is configured as an in-memory DB for local dev in `src/main/resources/application.yml`.

## Speed tips for development

Initial Maven runs download dependencies and can be slow. Use these tips to speed up iteration:

- Run Maven in parallel and skip tests during fast iteration:

```powershell
# use one thread per CPU core and skip tests
.\mvnw.cmd -T 1C -DskipTests package
```

- Use offline mode once dependencies are cached:

```powershell
.\mvnw.cmd -o package
```

- Add a `settings.xml` with a nearby mirror or your company Nexus/Artifactory. A recommended file is included at `.m2-settings/settings.xml` — copy it to your user `.m2`:

```powershell
# copy recommended settings to your user Maven dir
md "$env:USERPROFILE\.m2" -ErrorAction SilentlyContinue
Copy-Item -Path .\.m2-settings\settings.xml -Destination "$env:USERPROFILE\.m2\settings.xml" -Force
```

- Exclude your project and `%USERPROFILE%\.m2` from Windows Defender/antivirus scanning to reduce IO overhead if your policy allows.
I had