CXXFLAGS ?= -O3 -march=native -ffast-math -std=c++17 -Wall
lattice: lattice.cpp
	$(CXX) $(CXXFLAGS) -o $@ $<
test: lattice
	python3 test_lattice.py
clean:
	rm -f lattice
.PHONY: test clean
