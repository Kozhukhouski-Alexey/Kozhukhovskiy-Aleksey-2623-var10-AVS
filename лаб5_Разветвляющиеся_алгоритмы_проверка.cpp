#include <iostream>

int calcY(int X, int A, int B, int C, int D) {
    if (X >= 5) {
        return A * X - B;
    } else {
        return C * C * X + 5 * D;
    }
}

int main() {
    int A = 8, B = 1, C = 2, D = 1;
    int X1 = 7, X2 = 2;

    std::cout << "Case 1 (X = " << X1 << " >= 5): Y = AX - B = "
              << calcY(X1, A, B, C, D) << '\n';
    std::cout << "Case 2 (X = " << X2 << " < 5):  Y = C^2*X + 5D = "
              << calcY(X2, A, B, C, D) << '\n';
    return 0;
}
