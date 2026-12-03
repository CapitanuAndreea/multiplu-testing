package org.example;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class EquivalencePartitioningTest {

    @Test
    void testEP1_BothPropertiesSatisfied() {
        int[] a = {33};
        assertEquals(1, Multiplu.multiplu(a, 1, 3));
    }

    @Test
    void testEP2_OnlyMultiple() {
        int[] a = {12};
        assertEquals(0, Multiplu.multiplu(a, 1, 3));
    }

    @Test
    void testEP3_OnlyLastDigit() {
        int[] a = {13};
        assertEquals(0, Multiplu.multiplu(a, 1, 3));
    }

    @Test
    void testEP4_NeitherPropertySatisfied() {
        int[] a = {14};
        assertEquals(0, Multiplu.multiplu(a, 1, 3));
    }

    @Test
    void testEP5_MixedElements() {
        int[] a = {33, 12, 13, 14};
        assertEquals(1, Multiplu.multiplu(a, 4, 3));
    }

    @Test
    void testEP6_AllElementsSatisfy() {
        int[] a = {22, 42, 62};
        assertEquals(3, Multiplu.multiplu(a, 3, 2));
    }

    @Test
    void testEP7_DifferentK() {
        int[] a = {10, 15, 20};
        assertEquals(1, Multiplu.multiplu(a, 3, 5));
    }
}
