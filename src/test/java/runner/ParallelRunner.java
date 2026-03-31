package runner;

import com.intuit.karate.junit5.Karate;
import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * ParallelRunner — executes all feature files in parallel.
 *
 * Run specific tags:
 *   mvn test -Dkarate.options="--tags @smoke"
 *   mvn test -Dkarate.options="--tags @regression"
 *   mvn test -Dkarate.options="--tags @users"
 *   mvn test -Dkarate.options="--tags @negative"
 *
 * Run with environment:
 *   mvn test -Denv=qa
 *
 * Author: Aftab Sayyad — QA Automation Engineer
 */
public class ParallelRunner {

    @Test
    void testParallel() {
        // ── Parallel execution across all features ──────────────
        Results results = Runner.path("classpath:features")
                .outputCucumberJson(true)        // for Cucumber HTML report
                .outputJunitXml(true)            // for Jenkins/CI integration
                .parallel(4);                    // 4 threads in parallel

        // ── Print summary to console ────────────────────────────
        System.out.println("\n");
        System.out.println("╔══════════════════════════════════════════════════╗");
        System.out.println("║         KARATE API TEST EXECUTION SUMMARY        ║");
        System.out.println("╠══════════════════════════════════════════════════╣");
        System.out.printf( "║  ✔ Passed Scenarios  : %-25d ║%n", results.getPassCount());
        System.out.printf( "║  ✘ Failed Scenarios  : %-25d ║%n", results.getFailCount());
        System.out.printf( "║  ⏱ Duration (ms)     : %-25d ║%n", results.getElapsedTime());
        System.out.println("╚══════════════════════════════════════════════════╝");
        System.out.println("\n  📊 Cucumber Report → target/karate-reports/\n");

        // Fail the build if any scenario failed
        assertEquals(0, results.getFailCount(),
                results.getErrorMessages());
    }
}
