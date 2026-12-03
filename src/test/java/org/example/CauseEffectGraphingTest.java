package org.example;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class CauseEffectGraphingTest {

    @Test
    void testCEG1_TrueTrue() {
        int[] a = {77};
        assertEquals(1, Multiplu.multiplu(a, 1, 7));
    }

    @Test
    void testCEG2_TrueFalse() {
        int[] a = {14};
        assertEquals(0, Multiplu.multiplu(a, 1, 7));
    }

    @Test
    void testCEG3_FalseTrue() {
        int[] a = {17};
        assertEquals(0, Multiplu.multiplu(a, 1, 7));
    }

    @Test
    void testCEG4_FalseFalse() {
        int[] a = {18};
        assertEquals(0, Multiplu.multiplu(a, 1, 7));
    }
}
