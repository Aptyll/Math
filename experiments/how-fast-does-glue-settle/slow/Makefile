CFLAGS = -O3 -march=native
all: heatbath rectangles knots
heatbath: heatbath.c
	$(CC) $(CFLAGS) $< -o $@ -lm
rectangles: rectangles.c
	$(CC) $(CFLAGS) -fopenmp $< -o $@ -lm
knots: knots.c
	$(CC) $(CFLAGS) -ffast-math $< -o $@ -lm
