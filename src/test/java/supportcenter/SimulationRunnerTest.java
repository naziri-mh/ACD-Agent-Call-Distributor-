package supportcenter;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** System test: runs the full demo scenario end to end and checks the final state. */
class SimulationRunnerTest {

    private Agent a1;
    private Agent a2;
    private Agent a3;
    private Agent a4;
    private Agent a5;
    private Agent a6;
    private List<Agent> agents;
    private Reporter reporter;
    private SimulationClock clock;
    private SupportSystem system;

    @BeforeEach
    void setUp() {
        a1 = new Agent("A1", Agent.Status.OFFLINE);
        a2 = new Agent("A2", Agent.Status.OFFLINE);
        a3 = new Agent("A3");
        a4 = new Agent("A4");
        a5 = new Agent("A5");
        a6 = new Agent("A6");
        agents = List.of(a1, a2, a3, a4, a5, a6);
        reporter = new Reporter();
        clock = new SimulationClock();
        system = new SupportSystem(agents, new QueueManager(), reporter, new FirstAvailableStrategy(), clock);
    }

    private List<ScenarioStep> demoScenario() {
        return List.of(
                ScenarioStep.messageArrival("C1", "Ayşe Yılmaz", "Şifremi unuttum"),
                ScenarioStep.messageArrival("C1", "Ayşe Yılmaz", "Telefon numaram da değişti"),
                ScenarioStep.agentGoesOnline(a1),
                ScenarioStep.messageArrival("C2", "Mehmet Kaya", "Faturamı göremiyorum"),
                ScenarioStep.messageArrival("C3", "Elif Demir", "Hesabım kilitlendi"),
                ScenarioStep.agentGoesOnline(a2),
                ScenarioStep.messageArrival("C4", "Can Öztürk", "Kargo takibi çalışmıyor"),
                ScenarioStep.messageArrival("C5", "Zeynep Arslan", "İptal talebi"),
                ScenarioStep.messageArrival("C6", "Burak Şahin", "Ürün iade süreci"),
                ScenarioStep.messageArrival("C7", "Selin Aydın", "Ödeme hatası"),
                ScenarioStep.agentShiftEnd(a5),
                ScenarioStep.jobCompletion(a3),
                ScenarioStep.jobCompletion(a4),
                ScenarioStep.jobCompletion(a6),
                ScenarioStep.jobCompletion(a1),
                ScenarioStep.jobCompletion(a2),
                ScenarioStep.jobCompletion(a3),
                ScenarioStep.jobCompletion(a4));
    }

    @Test
    void shouldFinishDemoScenarioWithAllConversationsCompleted() {
        reporter.reportInitialStatus(agents);
        new SimulationRunner(system, demoScenario(), reporter, clock, 30).run();
        reporter.reportFinalSummary(agents);

        assertEquals(0, system.getNormalQueueCount());
        assertEquals(0, system.getPriorityQueueCount());
        assertEquals(0, system.getBusyCount());
        assertEquals(5, system.getAvailableCount());
        assertEquals(1, system.getOfflineCount());
    }

    @Test
    void shouldCountAssignedAndCompletedPerAgent() {
        new SimulationRunner(system, demoScenario(), reporter, clock, 30).run();

        assertEquals(2, a3.getAssignedCount());
        assertEquals(2, a3.getCompletedCount());
        assertEquals(1, a5.getAssignedCount());
        assertEquals(0, a5.getCompletedCount());
        assertTrue(a5.isOffline());
    }

    @Test
    void shouldAdvanceClockOncePerStep() {
        new SimulationRunner(system, demoScenario(), reporter, clock, 30).run();

        assertEquals(18 * 30L, clock.now());
    }
}
