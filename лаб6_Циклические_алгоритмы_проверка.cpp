#include <iostream>

int main() {
    int a = 1, b = 6, h = 1;
    int sum = 0;

    for (int x = a; x <= b; x += h) {
        int y = 5 * x + 1;
        sum += y;
    }

    std::cout << "Result: " << sum << '\n';
    return 0;
}
