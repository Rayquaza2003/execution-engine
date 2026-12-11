# The browser test bench (tools/web_ui.cpp) as a container, for hosting.
# docker build -t exec-engine . && docker run -p 8080:10000 exec-engine
FROM ubuntu:24.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends g++-14 cmake make && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
# NATIVE=OFF: no -march=native, because the build host and the host that runs the
# image can be different CPUs (an instruction the run host lacks kills it with SIGILL).
RUN cmake -B build -DCMAKE_CXX_COMPILER=g++-14 -DNATIVE=OFF \
          -DCMAKE_EXE_LINKER_FLAGS="-static-libstdc++ -static-libgcc" \
    && cmake --build build -j --target web_ui

FROM ubuntu:24.04
COPY --from=build /app/build/web_ui /app/build/web_ui
COPY --from=build /app/web /app/web
USER nobody
# Render sets PORT (default 10000).
CMD ["sh", "-c", "exec /app/build/web_ui --public ${PORT:-10000}"]
