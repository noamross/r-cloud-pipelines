// The loops of k1_loops.R with the types of Rcpp
#include <Rcpp.h>
#include <algorithm>
#include <string>
#include <vector>
using namespace Rcpp;

// [[Rcpp::export]]
LogicalVector keep_rcpp(IntegerVector person, IntegerVector day, int gap) {
  R_xlen_t n = person.size();
  LogicalVector out(n);
  int who = 0, last = 0;
  for (R_xlen_t i = 0; i < n; i++) {
    if (i == 0 || person[i] != who || day[i] - last >= gap) { out[i] = true; who = person[i]; last = day[i]; }
  }
  return out;
}

// [[Rcpp::export]]
double dtw_rcpp(NumericVector x, NumericVector y) {
  int n = x.size(), m = y.size();
  std::vector<double> d((n + 1) * (m + 1), R_PosInf);
  auto at = [&](int i, int j) -> double& { return d[i + j * (n + 1)]; };
  at(0, 0) = 0;
  for (int j = 0; j < m; j++) {
    checkUserInterrupt();
    for (int i = 0; i < n; i++)
      at(i + 1, j + 1) = std::abs(x[i] - y[j]) + std::min(std::min(at(i, j + 1), at(i + 1, j)), at(i, j));
  }
  return at(n, m);
}

// [[Rcpp::export]]
NumericMatrix sir_rcpp(NumericMatrix u1, NumericMatrix u2, double pop, double beta, double gamma) {
  int days = u1.nrow(), runs = u1.ncol();
  NumericMatrix out(days, runs);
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

// [[Rcpp::export]]
NumericMatrix pairs_rcpp(IntegerMatrix a) {
  int q = a.nrow(), n = a.ncol();
  const int* p = a.begin();
  NumericMatrix out(n, n);
  for (int j = 0; j < n; j++) {
    checkUserInterrupt();
    for (int i = 0; i < n; i++) {
      int same = 0;
      for (int k = 0; k < q; k++) same += p[k + i * q] == p[k + j * q];
      out(i, j) = static_cast<double>(same) / q;
    }
  }
  return out;
}

// [[Rcpp::export]]
List parse_rcpp(CharacterVector s) {
  R_xlen_t n = s.size();
  List out(n);
  for (R_xlen_t i = 0; i < n; i++) {
    std::string str = Rf_translateCharUTF8(s[i]);
    size_t pairs = str.empty() ? 0 : std::count(str.begin(), str.end(), ';') + (str.back() != ';');
    CharacterVector values(pairs), keys(pairs);
    size_t start = 0, j = 0;
    while (start < str.size()) {
      size_t end = str.find(';', start);
      if (end == std::string::npos) end = str.size();
      size_t eq = str.find('=', start);
      if (eq >= end) stop("no '=' in string %d", i + 1);
      keys[j] = String(str.substr(start, eq - start), CE_UTF8);
      values[j] = String(str.substr(eq + 1, end - eq - 1), CE_UTF8);
      start = end + 1; j++;
    }
    values.names() = keys;
    out[i] = values;
  }
  return out;
}
