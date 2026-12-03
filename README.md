# Multiplu - Software Testing Project

## 1. Project Overview

This is a university software testing project based on a
Java implementation of a Romanian Computer Science
Baccalaureate exercise.

The method under test is `multiplu()`, which returns
the number of elements in an array that are multiples
of a given number `k` and have their last digit equal
to `k`.

The project contains the implementation, unit tests,
code coverage reports and the control flow graph.

## 2. Technologies Used

| Technology | Purpose |
|------------|---------|
| Java | Programming language |
| IntelliJ IDEA | Integrated development environment |
| Maven | Build and dependency management |
| JUnit 5 | Unit testing |
| JaCoCo | Code coverage analysis |
| Draw.io | Control flow graph |
| Git | Version control |
| GitHub | Repository hosting and collaboration |

The exact dependency versions and Java configuration
are defined in the `pom.xml` file.

## 3. Prerequisites

Before cloning the project, make sure you have the
following tools installed.

### 3.1. Git

Download and install Git:

https://git-scm.com/downloads

To verify the installation, open a terminal and run:

```bash
git --version
```

### 3.2. IntelliJ IDEA

Download and install IntelliJ IDEA:

https://www.jetbrains.com/idea/download/

The free version is sufficient for this project.

### 3.3. Java Development Kit (JDK)

The project requires a JDK compatible with the Java
version specified in `pom.xml`.

You can download a JDK directly from IntelliJ IDEA,
so installing it manually is not necessary.

### 3.4. Maven

A separate Maven installation is not required.

IntelliJ IDEA provides a bundled Maven distribution
that can be used to compile the project, download
dependencies and run tests.

## 4. Clone the Repository

Make sure you have accepted the GitHub collaborator
invitation before attempting to clone the repository.

### Option A - Clone Using IntelliJ IDEA (Recommended)

1. Open IntelliJ IDEA.
2. On the welcome screen, select `Get from VCS`
   or `Clone Repository`.
3. Select Git as the version control system.
4. Open the project repository on GitHub.
5. Click the green `Code` button.
6. Select HTTPS and copy the repository URL.
7. Paste the URL into IntelliJ IDEA.
8. Select a local directory where the project
   will be stored.
9. Click `Clone`.
10. Sign in to GitHub if authentication is required.
11. Click `Trust Project` if prompted.
12. Wait for IntelliJ IDEA to finish loading
    and indexing the project.

If IntelliJ IDEA is already open, the clone option
can also be accessed from:

`File -> New -> Project from Version Control`

### Option B - Clone Using the Terminal

Copy the HTTPS repository URL from GitHub.

Open a terminal and run:

```bash
git clone <repository-url>
```

Replace `<repository-url>` with the actual URL.

Navigate to the cloned project:

```bash
cd multiplu-testing
```

Open IntelliJ IDEA, select `File -> Open` and choose
the cloned project directory.

## 5. Configure the Project

### 5.1. Configure the JDK

After opening the project:

1. Go to `File -> Project Structure`.
2. Select `Project`.
3. Check the `SDK` field.
4. Select an installed JDK compatible with the
   Java version specified in `pom.xml`.
5. If no compatible JDK is available, select
   `Download JDK`.
6. Download the required Java version.
7. Set the language level to `SDK default`.
8. Click `Apply` and then `OK`.

To check the required Java version, open `pom.xml`
and look for properties such as:

- `maven.compiler.source`
- `maven.compiler.target`
- `maven.compiler.release`

Do not change the Java version in `pom.xml` simply
to match your local configuration.

Configure your local JDK to match the project instead.

### 5.2. Configure Maven

1. Go to:

   `File -> Settings -> Build, Execution, Deployment
   -> Build Tools -> Maven`

2. Locate the `Maven home path` setting.
3. Select `Bundled Maven`.
4. Make sure Maven is not configured to work offline.
5. Under the Maven `Runner` settings, make sure
   the selected JRE is compatible with the project JDK.
6. Click `Apply` and then `OK`.

### 5.3. Reload Maven Dependencies

The `pom.xml` file already contains the required
dependencies and plugins.

There is no need to install JUnit or JaCoCo manually.

To download and load the dependencies:

1. Open the Maven tool window from the right sidebar
   of IntelliJ IDEA.

   Alternatively, go to:

   `View -> Tool Windows -> Maven`

2. Click `Reload All Maven Projects`.
3. Wait for Maven to download all dependencies
   and plugins.
4. Wait for IntelliJ IDEA to finish indexing.

If the Maven tool window is not available:

1. Locate `pom.xml` in the Project window.
2. Right-click the file.
3. Select `Add as Maven Project`, if available.
4. Open the Maven tool window and reload the project.

An internet connection is required when downloading
dependencies for the first time.

## 6. Compile the Project

The recommended approach is to execute Maven goals
directly from IntelliJ IDEA.

1. Open the Maven tool window.
2. Click `Execute Maven Goal`.
3. Enter the following command:

```bash
clean compile
```

4. Press Enter.
5. Wait for the compilation to finish.

The console should display:

```text
BUILD SUCCESS
```

Do not include the `mvn` prefix when using
`Execute Maven Goal` inside IntelliJ IDEA.

## 7. Run All Unit Tests

Open the Maven tool window and select
`Execute Maven Goal`.

Run:

```bash
clean test
```

This command removes previous build results,
compiles the source code and executes all unit tests.

Before the mutation testing implementation,
the project contains 31 unit tests:

| Test suite | Number of tests |
|------------|-----------------|
| Equivalence Partitioning | 7 |
| Boundary Value Analysis | 17 |
| Cause-Effect Graphing | 4 |
| MC/DC | 3 |
| Total | 31 |

The expected console output is:

```text
Tests run: 31, Failures: 0, Errors: 0, Skipped: 0

BUILD SUCCESS
```

Make sure all existing tests pass before making
any changes to the project.

Note: The project tests a static method and does
not require a `main()` method. It is intended to
be executed through JUnit tests.

## 8. Run Individual Test Suites

Each testing technique has its own JUnit test class.

To execute a single test suite, use the Maven
`Execute Maven Goal` option with one of the
following commands.

### 8.1. Equivalence Partitioning (EP)

```bash
clean test -Dtest=EquivalencePartitioningTest
```

Expected number of tests: 7.

### 8.2. Boundary Value Analysis (BVA)

```bash
clean test -Dtest=BoundaryValueAnalysisTest
```

Expected number of tests: 17.

### 8.3. Cause-Effect Graphing (CEG)

```bash
clean test -Dtest=CauseEffectGraphingTest
```

Expected number of tests: 4.

### 8.4. Modified Condition/Decision Coverage (MC/DC)

```bash
clean test -Dtest=MCDCTest
```

Expected number of tests: 3.

Each test suite must be executed separately when
comparing coverage results or mutation scores.

The `clean` phase removes previous build and
coverage data, preventing cumulative coverage
results between separate executions.

## 9. Project Structure

```text
multiplu-testing/
|
|-- coverage-reports/
|   |-- EP/
|   |-- BVA/
|   |-- CEG/
|   |-- MCDC/
|
|-- diagrams/
|   |-- multiplu-cfg.drawio
|   |-- multiplu-cfg.webp
|
|-- src/
|   |-- main/
|   |   |-- java/
|   |       |-- org/example/
|   |           |-- Multiplu.java
|   |
|   |-- test/
|       |-- java/
|           |-- org/example/
|               |-- EquivalencePartitioningTest.java
|               |-- BoundaryValueAnalysisTest.java
|               |-- CauseEffectGraphingTest.java
|               |-- MCDCTest.java
|
|-- .gitignore
|-- pom.xml
|-- README.md
```

The `target/` directory is generated automatically
when Maven builds the project.

It is excluded from Git and will not be present
immediately after cloning the repository.

## 10. Important Files and Directories

### Multiplu.java

Location:

`src/main/java/org/example/Multiplu.java`

Contains the original Java implementation of
the method under test.

All testing techniques and mutation testing
experiments are based on this method.

### EquivalencePartitioningTest.java

Location:

`src/test/java/org/example/EquivalencePartitioningTest.java`

Contains the 7 tests derived using Equivalence
Partitioning.

### BoundaryValueAnalysisTest.java

Location:

`src/test/java/org/example/BoundaryValueAnalysisTest.java`

Contains the 17 tests derived using Boundary
Value Analysis.

### CauseEffectGraphingTest.java

Location:

`src/test/java/org/example/CauseEffectGraphingTest.java`

Contains the 4 tests derived using Cause-Effect
Graphing.

### MCDCTest.java

Location:

`src/test/java/org/example/MCDCTest.java`

Contains the 3 tests derived using Modified
Condition/Decision Coverage.

### pom.xml

Contains the Maven project configuration,
including:

- Java compiler configuration;
- JUnit dependencies;
- Maven Surefire Plugin;
- JaCoCo Maven Plugin;
- Build configuration.

Additional mutation testing plugins may be
configured in this file later.

### coverage-reports/

Contains the previously generated JaCoCo reports
for each individual test suite.

These reports are intentionally included in the
repository because they represent experimental
results required for the project documentation.

### diagrams/

Contains the control flow graph of the method
under test.

The `.drawio` file can be opened and edited at:

https://app.diagrams.net/

The exported image can be used directly in
the project documentation.

### .gitignore

Defines which local and automatically generated
files should not be committed to GitHub.

## 11. View JaCoCo Coverage Reports

JaCoCo is already configured in `pom.xml`.

After executing a test suite through Maven,
the generated coverage report is located at:

```text
target/site/jacoco/index.html
```

To open the report:

1. Locate the file in the Project window.
2. Right-click `index.html`.
3. Select `Open In -> Browser`.
4. Open the `org.example` package.
5. Select the `Multiplu` class.
6. Inspect the `multiplu(int[], int, int)` method.

Previously saved reports can also be opened directly:

```text
coverage-reports/EP/index.html
coverage-reports/BVA/index.html
coverage-reports/CEG/index.html
coverage-reports/MCDC/index.html
```

### Existing Coverage Results

| Test suite | Tests | Instructions | Branches | Lines |
|------------|------:|-------------:|---------:|------:|
| EP | 7 | 100% | 100% | 100% |
| BVA | 17 | 100% | 100% | 100% |
| CEG | 4 | 100% | 100% | 100% |
| MC/DC | 3 | 100% | 100% | 100% |

These results refer exclusively to the
`multiplu()` method, not the entire class.

The class-level instruction coverage is 89%
because the implicit constructor is not tested.

JaCoCo does not directly measure MC/DC.
MC/DC satisfaction was demonstrated analytically
using independence pairs.

### Saving a New Coverage Report

If a new report needs to be preserved:

1. Run the required test suite separately.
2. Locate `target/site/jacoco`.
3. Copy the entire `jacoco` directory.
4. Paste it into `coverage-reports`.
5. Rename the copied directory appropriately.

Do not copy only the `index.html` file because
the report requires additional HTML, CSS and
resource files.

Always save the report before running another
Maven command containing `clean`.

## 12. Troubleshooting

### Unresolved Maven Plugin or Dependency

Example:

```text
Unresolved plugin:
org.apache.maven.plugins:maven-surefire-plugin:3.5.2
```

This can happen when Maven has not finished
downloading or indexing its dependencies.

To resolve it:

1. Check your internet connection.
2. Open the Maven tool window.
3. Make sure Maven is not working offline.
4. Click `Reload All Maven Projects`.
5. Wait for the download and indexing to finish.
6. Reload Maven again if necessary.
7. Run `clean test`.

Do not immediately change dependency or plugin
versions in `pom.xml`.

### The Term 'mvn' Is Not Recognized

Example:

```text
The term 'mvn' is not recognized
```

This means Maven is not installed globally
or is not available in the system PATH.

A global Maven installation is not required.

Use IntelliJ IDEA's bundled Maven instead:

1. Open the Maven tool window.
2. Click `Execute Maven Goal`.
3. Enter:

```bash
clean test
```

Do not include the `mvn` prefix.

### Invalid JDK or Java Version

If the project fails to compile because of
an incompatible Java version:

1. Open `pom.xml`.
2. Check the configured Java version.
3. Go to `File -> Project Structure -> Project`.
4. Select a compatible JDK.
5. Check the Maven Runner JRE configuration.
6. Reload Maven.
7. Run `clean test` again.

### JUnit Imports Are Highlighted in Red

If IntelliJ IDEA cannot resolve JUnit imports:

1. Make sure the project was opened as a
   Maven project.
2. Reload all Maven projects.
3. Wait for dependencies to finish downloading.
4. Verify that `src/test/java` is recognized
   as a Test Sources Root.

Do not download JUnit JAR files manually.

### JaCoCo Report Is Missing

Make sure the tests were executed through Maven,
not only through IntelliJ IDEA's built-in
JUnit runner.

Run:

```bash
clean test
```

Check the following directory:

```text
target/site/jacoco/
```

If the report was not generated automatically,
try:

```bash
jacoco:report
```

### The target Directory Is Missing

This is normal immediately after cloning.

The directory is excluded from Git because it
contains automatically generated build files.

Run `clean compile` or `clean test` to generate it.

## 13. Continuing Development

The following requirements have already been
implemented:

- Requirement 1: Equivalence Partitioning,
  Boundary Value Analysis and Cause-Effect Graphing.
- Requirement 2: Code coverage analysis with JaCoCo.
- Requirement 3: Control flow graph, cyclomatic
  complexity and linearly independent circuits.
- Requirement 4: Modified Condition/Decision
  Coverage (MC/DC).

The remaining requirements concern equivalent
mutants, non-equivalent mutants and mutation testing.

Before starting the remaining requirements:

1. Clone the repository.
2. Configure the JDK.
3. Reload Maven.
4. Run all 31 existing tests.
5. Verify that all tests pass.
6. Review the original implementation and
   the four existing test suites.
7. Review the project documentation.

Preserve the original implementation and existing
test suites so that mutation testing results can
be compared against the same baseline.

Manual mutants should be kept separate from the
original implementation, or introduced temporarily
and reverted after the experiment.

## 14. Git Collaboration

Before starting development, make sure your local
repository is up to date.

```bash
git checkout main
git pull origin main
```

Create a separate branch for mutation testing:

```bash
git checkout -b feature/mutation-testing
```

After implementing and testing your changes:

```bash
git status
git add .
git commit -m "Implement mutation testing"
git push -u origin feature/mutation-testing
```

Review the files listed by `git status` before
committing them.

Do not commit automatically generated build files,
local IDE settings or temporary mutant files.

Once the implementation is complete, create a
Pull Request on GitHub to merge the changes
into the `main` branch.