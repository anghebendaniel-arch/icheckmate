// O Stockfish do app como programa de linha de comando (C02b1): no app, quem
// liga a entrada e a saída do motor é o plugin (sfio.cpp); aqui são a entrada
// e a saída padrão. O main é o do main.cpp do Stockfish (GPL-3), de
// Copyright (C) 2004-2026 The Stockfish developers.
#include <iostream>
#include <memory>
#include <utility>

#include "attacks.h"
#include "misc.h"
#include "position.h"
#include "tune.h"
#include "uci.h"

namespace StockfishLight::sfio {
std::istream& in() { return std::cin; }
std::ostream& out() { return std::cout; }
}  // namespace StockfishLight::sfio

using namespace StockfishLight;

int main(int argc, char* argv[]) {
    std::cout << engine_info() << std::endl;

    Attacks::init();
    Position::init();

    auto cli = CommandLine(argc, argv);
    auto uci = std::make_unique<UCIEngine>(std::move(cli));

    Tune::init(uci->engine_options());

    uci->loop();

    return 0;
}
