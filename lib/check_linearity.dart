typedef Vector = List<double>;

typedef Transformation = Vector Function(Vector v);

Vector addVectors(Vector v1, Vector v2) {
  if (v1.length != v2.length) {
    throw ArgumentError("Vektor harus punya dimensi yang sama");
  }
  
  Vector result = [];
  for (int i = 0; i < v1.length; i++) {
    result.add(v1[i] + v2[i]);
  }
  return result;
}

Vector scalarMult(double k, Vector v) {
  return v.map((element) => k * element).toList();
}

bool vectorsAreEqual(Vector v1, Vector v2, {double tolerance = 1e-9}) {
  if (v1.length != v2.length) return false;
  
  for (int i = 0; i < v1.length; i++) {
    if ((v1[i] - v2[i]).abs() > tolerance) {
      return false; 
    }
  }
  return true; 
}

bool checkLinearity(Transformation T_func, int dimension) {
  
  Vector u, v;
  if (dimension == 2) {
    u = [1.0, 2.0];
    v = [3.0, 4.0];
  } else if (dimension == 3) {
    u = [1.0, 2.0, 3.0];
    v = [4.0, 5.0, 6.0];
  } else if (dimension == 4) {
    u = [1.0, 2.0, 3.0, 4.0];
    v = [5.0, 6.0, 7.0, 8.0];
  } else {
    throw ArgumentError("Dimensi tidak didukung");
  }
  double k = 2;

  Vector u_plus_v = addVectors(u, v);
  Vector kiri_1 = T_func(u_plus_v); 
  
  Vector T_u = T_func(u); 
  Vector T_v = T_func(v);
  Vector kanan_1 = addVectors(T_u, T_v);

  bool aksioma_1_lolos = vectorsAreEqual(kiri_1, kanan_1);

  Vector k_u = scalarMult(k, u);
  Vector kiri_2 = T_func(k_u);
  
  Vector kanan_2 = scalarMult(k, T_func(u)); 

  bool aksioma_2_lolos = vectorsAreEqual(kiri_2, kanan_2);

  return aksioma_1_lolos && aksioma_2_lolos;
}

