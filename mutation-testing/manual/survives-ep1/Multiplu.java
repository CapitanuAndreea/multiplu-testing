package org.example;

public class Multiplu {

    public static int multiplu(int[] a, int n, int k) {
        int count = 0;

        for (int i = 0; i < n; i++) {
            if (a[i] % k == 0 && a[i] % 10 == 3) {
                count++;
            }
        }

        return count;
    }
}
