// The loops of k1_loops.R with the types of cpp11
#include <cpp11.hpp>
#include <algorithm>
#include <cmath>
#include <string>
#include <vector>
using namespace cpp11;

[[cpp11::register]]
writable::logicals keep_cpp11(integers person, integers day, int gap) {
  R_xlen_t n = person.size();
  writable::logicals out(n);
  int who = 0, last = 0;
  for (R_xlen_t i = 0; i < n; i++) {
    bool take = i == 0 || person[i] != who || day[i] - last >= gap;
    if (take) { who = person[i]; last = day[i]; }
    out[i] = take ? TRUE : FALSE;
  }
  return out;
}

[[cpp11::register]]
double dtw_cpp11(doubles x, doubles y) {
  int n = x.size(), m = y.size();
  std::vector<double> d((n + 1) * (m + 1), R_PosInf);
  auto at = [&](int i, int j) -> double& { return d[i + j * (n + 1)]; };
  at(0, 0) = 0;
  for (int j = 0; j < m; j++) {
    check_user_interrupt();
    double yj = y[j];
    for (int i = 0; i < n; i++)
      at(i + 1, j + 1) = std::abs(x[i] - yj) + std::min(std::min(at(i, j + 1), at(i + 1, j)), at(i, j));
  }
  return at(n, m);
}

[[cpp11::register]]
writable::doubles_matrix<> sir_cpp11(doubles_matrix<> u1, doubles_matrix<> u2, double pop, double beta, double gamma) {
  int days = u1.nrow(), runs = u1.ncol();
  writable::doubles_matrix<> out(days, runs);
  for (int r = 0; r < runs; r++) {
    double s = pop - 10, i = 10;
    for (int d = 0; d < days; d++) {
      double fresh = std::floor(s * (1 - std::exp(-beta * i / pop)) + u1(d, r));
      double gone = std::floor(i * gamma + u2(d, r));
      s -= fresh; i += fresh - gone; out(d, r) = i;
    }
  }
  return out;
}

[[cpp11::register]]
writable::doubles_matrix<> pairs_cpp11(integers_matrix<> a) {
  int q = a.nrow(), n = a.ncol();
  const int* p = INTEGER_RO(a.data());
  writable::doubles_matrix<> out(n, n);
  for (int j = 0; j < n; j++) {
    check_user_interrupt();
    for (int i = 0; i < n; i++) {
      int same = 0;
      for (int k = 0; k < q; k++) same += p[k + i * q] == p[k + j * q];
      out(i, j) = static_cast<double>(same) / q;
    }
  }
  return out;
}

[[cpp11::register]]
writable::list parse_cpp11(strings s) {
  R_xlen_t n = s.size();
  writable::list out(n);
  for (R_xlen_t i = 0; i < n; i++) {
    std::string str(s[i]);
    R_xlen_t pairs = str.empty() ? 0 : std::count(str.begin(), str.end(), ';') + (str.back() != ';');
    writable::strings values(pairs), keys(pairs);
    size_t start = 0;
    R_xlen_t j = 0;
    while (start < str.size()) {
      size_t end = str.find(';', start);
      if (end == std::string::npos) end = str.size();
      size_t eq = str.find('=', start);
      if (eq >= end) stop("no '=' in string %d", static_cast<int>(i + 1));
      keys[j] = str.substr(start, eq - start);
      values[j] = str.substr(eq + 1, end - eq - 1);
      start = end + 1; j++;
    }
    values.attr("names") = keys;
    out[i] = values;
  }
  return out;
}
