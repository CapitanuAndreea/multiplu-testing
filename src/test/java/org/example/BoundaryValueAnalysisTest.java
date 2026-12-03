package org.example;

import org.junit.jupiter.api.Test;
import java.util.Arrays;

import static org.junit.jupiter.api.Assertions.assertEquals;

class BoundaryValueAnalysisTest {

    private int[] createArray(int n, int value) {
        int[] a = new int[n];
        Arrays.fill(a, value);
        return a;
    }

    @Test
    void testBVA1_NominalCase() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 500), 50, 5));
    }

    // Boundary values for n

    @Test
    void testBVA2_MinN() {
        assertEquals(0, Multiplu.multiplu(
                createArray(1, 500), 1, 5));
    }

    @Test
    void testBVA3_MinNPlusOne() {
        assertEquals(0, Multiplu.multiplu(
                createArray(2, 500), 2, 5));
    }

    @Test
    void testBVA4_MaxNMinusOne() {
        assertEquals(0, Multiplu.multiplu(
                createArray(99, 500), 99, 5));
    }

    @Test
    void testBVA5_MaxN() {
        assertEquals(0, Multiplu.multiplu(
                createArray(100, 500), 100, 5));
    }

    // Boundary values for k

    @Test
    void testBVA6_MinK() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 500), 50, 1));
    }

    @Test
    void testBVA7_MinKPlusOne() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 500), 50, 2));
    }

    @Test
    void testBVA8_MaxKMinusOne() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 500), 50, 8));
    }

    @Test
    void testBVA9_MaxK() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 500), 50, 9));
    }

    // Boundary values for array elements

    @Test
    void testBVA10_MinElement() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 0), 50, 5));
    }

    @Test
    void testBVA11_MinElementPlusOne() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 1), 50, 5));
    }

    @Test
    void testBVA12_MaxElementMinusOne() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 998), 50, 5));
    }

    @Test
    void testBVA13_MaxElement() {
        assertEquals(0, Multiplu.multiplu(
                createArray(50, 999), 50, 5));
    }

    // Additional boundary cases

    @Test
    void testBVA14_LowerBoundaries() {
        int[] a = {1};
        assertEquals(1, Multiplu.multiplu(a, 1, 1));
    }

    @Test
    void testBVA15_UpperBoundaries() {
        assertEquals(100, Multiplu.multiplu(
                createArray(100, 999), 100, 9));
    }

    @Test
    void testBVA16_LogicalArrayLength() {
        int[] a = {33, 33};
        assertEquals(1, Multiplu.multiplu(a, 1, 3));
    }

    @Test
    void testBVA17_MinNNoMatchingElements() {
        int[] a = {33};
        assertEquals(0, Multiplu.multiplu(a, 1, 2));
    }
}
