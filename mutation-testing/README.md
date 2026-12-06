# Mutation testing for `multiplu`

This report covers requirements 5–7. The method under test is
[`Multiplu.multiplu(int[] a, int n, int k)`](../src/main/java/org/example/Multiplu.java).
It looks at the first `n` elements of `a` and counts an element only if it is
divisible by `k` **and** its last digit is `k`. In the exercise example, with
`k = 3`, the result is `4` because `273`, `63`, `93`, and `123` meet both
conditions.

The tests use `1 <= n <= 100`, `n <= a.length`, `0 <= a[i] < 1000` for the
elements being examined, and `1 <= k <= 9`. The lower bound for `k` follows
the existing test suites. Java cannot calculate the remainder `a[i] % k`
when `k` is zero.

## What is a mutant?

A **mutant** is a version of the method with an intentional change. A
**first-order mutant** has exactly one change. For example, changing the loop
condition from `i < n` to `i <= n` can make the loop inspect one extra element.
The rule that makes a change like this is called a **mutation operator**.

A test **kills** a mutant when it passes on the original method and fails on
the mutant. It might get a different return value or hit an unexpected
exception. If the test still passes, the mutant **survives that test**. A mutant
is **equivalent** if it behaves like the original for every valid input. It is
**non-equivalent** if even one valid input reveals a difference.

## 5. A first-order equivalent mutant

In the [equivalent mutant](manual/equivalent/Multiplu.java), the divisibility
check changes from `a[i] % k == 0` to `a[i] % k <= 0`.

For a non-negative element and a positive `k`, the remainder is always between
`0` and `k - 1`. The only remainder in that range that is less than or equal
to zero is zero itself. Both checks therefore give the same answer for every
element. The last-digit check runs in the same situations, the same elements
increase the count, and the method returns the same result for every valid
input. This proves equivalence for the whole input domain.

## 6. Two non-equivalent mutants tested with EP1

I used **EP1** from
[`EquivalencePartitioningTest`](../src/test/java/org/example/EquivalencePartitioningTest.java).
It calls the method with `a = [33]`, `n = 1`, and `k = 3` and expects `1`.
Both non-equivalent mutants were run against that exact test.

| Version | Single change | EP1 result | EP6 result |
|---|---|---|---|
| Original | — | Returns `1`, passes | Returns `3`, passes |
| [Equivalent mutant](manual/equivalent/Multiplu.java) | `a[i] % k == 0` becomes `a[i] % k <= 0` | Returns `1`, passes | Returns `3`, passes |
| [Mutant killed by EP1](manual/killed-by-ep1/Multiplu.java) | `count++` becomes `count--` | Returns `-1`, fails | Returns `-3`, fails |
| [Mutant that survives EP1](manual/survives-ep1/Multiplu.java) | `a[i] % 10 == k` becomes `a[i] % 10 == 3` | Returns `1`, passes | Returns `0`, fails |

The first non-equivalent mutant sees that `33` meets both conditions and
decreases the count. EP1 expects `1` and gets `-1`, which both kills the
mutant and proves it is non-equivalent.

The second mutant always looks for a last digit of `3`. EP1 also uses
`k = 3`, so it sees the same result as on the original. **EP6** shows the
difference. With `a = [22, 42, 62]`, `n = 3`, and `k = 2`, the original
counts all three elements. The mutant counts zero because none ends in `3`.
[Saved JUnit results](results/manual.csv)

## 7. Automated mutation testing with PIT and Major

I first checked that all 31 tests passed on the original. Then I measured
each of the four suites on its own. A mutant counted as killed for a suite
if at least one test in that suite failed on the mutant. Several failing
tests still count as one killed mutant.

- **PIT 1.20.3** changes Java bytecode, the compiled form of the method. The
  Maven profile selects `Multiplu` and the `DEFAULTS` operator set. The
  `pitest-junit5-plugin` dependency lets PIT run the existing JUnit 5 tests.
  The analysis ran with JDK 17. [PIT Maven documentation](https://pitest.org/quickstart/maven/)
- **Major 3.0.1** changes Java source expressions according to the rules in
  [`major.mml`](major.mml). The Major compiler plugin runs with JDK 11 and
  exports one Java file per mutant. The PowerShell script compiles each file
  separately and uses JUnit Platform Console 1.11.4 to run the four suites.
  This lets us keep the existing JUnit 5 tests, since Major's bundled
  analyzer supports JUnit 3 and 4. [Major documentation](https://mutation-testing.org/docs.html)

The **mutation score** is the percentage of non-equivalent mutants that a
suite kills.

```text
score = 100 × killed mutants / (generated mutants − equivalent mutants)
```

Every automatically generated mutant was killed by at least one suite. EP
alone killed all 10 Major mutants, and each suite killed all 8 PIT mutants.
That gives a valid input showing a difference for every generated mutant,
so the denominators are 10 and 8. The three manually written mutants belong
to the experiments for requirements 5 and 6.

| Suite | Requirement | Tests | PIT | Major | Major mutant that survived |
|---|---:|---:|---:|---:|---|
| Equivalence Partitioning (EP) | 1a | 7 | 8/8 = 100% | 10/10 = 100% | — |
| Boundary Value Analysis (BVA) | 1b | 17 | 8/8 = 100% | 9/10 = 90% | #9 |
| Cause-Effect Graphing (CEG) | 1c | 4 | 8/8 = 100% | 9/10 = 90% | #6 |
| Modified Condition/Decision Coverage (MC/DC) | 4 | 3 | 8/8 = 100% | 9/10 = 90% | #6 |

The saved reports show each mutant and its outcome. [PIT EP](results/pit-ep.xml) ·
[PIT BVA](results/pit-bva.xml) · [PIT CEG](results/pit-ceg.xml) ·
[PIT MC/DC](results/pit-mcdc.xml) · [Major mutant list](results/major-mutants.txt) ·
[Major results by suite](results/major.csv)

### Why the scores differ

Both tools generated the loop change `i < n` → `i <= n` and replaced each
of the two remainder operators with multiplication. PIT also changed
`count++` to `count--`, forced the outcome of three bytecode comparisons,
and replaced the return value with `0`. Each suite has a test that expects
a positive count, so each suite catches the constant-return mutant.
[Mutation operators in PIT](https://pitest.org/quickstart/mutators/)

Major's configured operators also replace each remainder with division
(**AOR**, arithmetic operator replacement), change equality to inequality
(**ROR**, relational operator replacement), and replace `A && B` with
`A`, `B`, or `A || B` (**COR**, conditional operator replacement).
Here `A` checks divisibility and `B` checks the last digit. Two of these
changes explain the lower scores:

- **BVA misses mutant #9, which keeps only the last-digit check.** Among the
  BVA inputs, any element whose last digit equals `k` also happens to be
  divisible by `k`. EP3 exposes the difference with `13` and `k = 3`.
  The original returns `0` because `13` is not divisible by `3`, and
  the mutant returns `1` because the last digit matches.
- **CEG and MC/DC miss mutant #6, which changes `% 10` to `/ 10`.**
  The positive cases use `77` with `k = 7` and `99` with `k = 9`.
  Java integer division gives `77 / 10 = 7` and `99 / 10 = 9`, which
  are also the remainders for these inputs. The negative cases that reach
  the last-digit check use `14` with `k = 7` and `18` with `k = 9`.
  Both calculations keep the check false. EP6 catches the difference.
  The original counts `22`, `42`, and `62` for `k = 2`. The mutant
  counts only `22` because the quotients are `2`, `4`, and `6`.

JaCoCo reports 100% branch coverage for the method in all four suites.
Coverage tells us which branches ran. The mutation scores show which
changes the tests could detect with the inputs and expected values they
used. The two tools exercised different sets of changes, which is why
their scores differ on the same suite.

## How I ran the experiments in IntelliJ IDEA

### Original tests and PIT

1. Open **View → Tool Windows → Maven** and select **Execute Maven Goal**.
   Run `test` to check the original program. The build should report 31
   passing tests.
2. With Maven running on JDK 17, open **Execute Maven Goal** again and paste
   the line below. It runs only EP and writes its reports to a directory
   named after the suite.

   ```text
   -Ppitest -DtargetTests=org.example.EquivalencePartitioningTest -DreportsDirectory=target/pit-reports/EquivalencePartitioningTest -Djacoco.skip=true test-compile org.pitest:pitest-maven:1.20.3:mutationCoverage
   ```

3. Run the same command three more times. Replace
   `EquivalencePartitioningTest` **in both places** with
   `BoundaryValueAnalysisTest`, `CauseEffectGraphingTest`, and `MCDCTest`,
   one suite per run. Look for `BUILD SUCCESS` and the mutation totals in
   the Run window. The HTML and XML reports are in
   `target/pit-reports/<test class>/`.

### Major

The project uses local copies of [Major 3.0.1 for Java 11](https://mutation-testing.org/downloads/),
[JDK 11](https://docs.aws.amazon.com/corretto/latest/corretto-11-ug/downloads-list.html),
and [JUnit Console 1.11.4](https://repo.maven.apache.org/maven2/org/junit/platform/junit-platform-console-standalone/1.11.4/).
For this IntelliJ setup, Major and JDK 11 were extracted under
`out/mutation-tools/`, and the JUnit Console JAR was placed directly in that
directory. This puts the tools outside the `target/` directory cleared by
`mvn clean`.

1. Open **File → Settings → Tools → External Tools** and click **+**.
2. Set **Name** to `Major - multiplu`, **Program** to `powershell.exe`,
   and **Working directory** to `$ProjectFileDir$`.
3. Paste this single line in **Arguments**. Use the actual folder and file
   names on your machine if they differ.

   ```text
   -NoProfile -ExecutionPolicy RemoteSigned -File "mutation-testing\run-experiment.ps1" -Experiment Major -JavaHome "out\mutation-tools\jdk11\jdk11.0.33_1" -MajorJar "out\mutation-tools\major\lib\major.jar" -JUnitConsole "out\mutation-tools\junit-platform-console-standalone-1.11.4.jar"
   ```

4. Save the tool and run it from **Tools → External Tools → Major - multiplu**.
   One launch measures all four suites separately. The Run window prints
   the four scores and the directory for that run.

The run directory is under `target/mutation-testing/Major/`. Open
`mutants.log` to see what each numbered mutant changes and `results.csv`
to see whether each suite killed it. The `junit/` directory contains the
individual test reports, and `mutants/` contains the generated Java files.

### Manual mutants

To repeat the EP1 and EP6 experiment, add another IntelliJ **External Tool**
with the same program and working directory. Name it `Manual mutants - multiplu`
and use these **Arguments**, with the path to your JDK 17 installation.

```text
-NoProfile -ExecutionPolicy RemoteSigned -File "mutation-testing\run-experiment.ps1" -Experiment Manual -JavaHome "C:\tools\jdk-17" -JUnitConsole "out\mutation-tools\junit-platform-console-standalone-1.11.4.jar"
```

Run it from **Tools → External Tools**. The Run window shows the results
for EP1 and EP6 on the original and the three manual variants. Each variant
is compiled into its own output directory. Reports are written under
`target/mutation-testing/Manual/`.
