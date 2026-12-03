package org.example;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class MCDCTest {

    @Test
    void testMCDC1_TrueTrue() {
        int[] a = {99};
        assertEquals(1, Multiplu.multiplu(a, 1, 9));
    }

    @Test
    void testMCDC2_TrueFalse() {
        int[] a = {18};
        assertEquals(0, Multiplu.multiplu(a, 1, 9));
    }

    @Test
    void testMCDC3_FalseTrue() {
        int[] a = {19};
        assertEquals(0, Multiplu.multiplu(a, 1, 9));
    }
}
