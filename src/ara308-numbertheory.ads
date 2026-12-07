--  Teoria dos números em inteiros de 64 bits (Long_Long_Integer).
--  A multiplicação modular é feita por "double-and-add" com adição
--  modular sem overflow, então funciona para qualquer módulo menor
--  que 2**63 sem estourar o inteiro de 64 bits.

package Ara308.NumberTheory is

   --  Aritmética modular -------------------------------------------
   function Mod_Mul (A, B, Modulus : Long_Long_Integer)
     return Long_Long_Integer;
   --  (A * B) mod Modulus, sem overflow, para 0 <= A, B < Modulus
   --  e 0 < Modulus < 2**63.

   function Mod_Pow (Base, Exponent, Modulus : Long_Long_Integer)
     return Long_Long_Integer;
   --  Base**Exponent mod Modulus (exponenciação rápida).

   --  Primalidade e crivo ------------------------------------------
   function Is_Prime (N : Long_Long_Integer) return Boolean;
   --  Miller-Rabin determinístico para 64 bits (bases 2, 3, 5, 7,
   --  11, 13, 17, 19, 23, 29, 31 e 37).

   function Sieve (Limit : Natural) return Prime_Vectors.Vector;
   --  Todos os primos até Limit (crivo de Eratóstenes).

   function Next_Prime (N : Long_Long_Integer) return Long_Long_Integer;
   --  O menor primo maior que N.

   function Nth_Prime (N : Positive) return Long_Long_Integer;
   --  O N-ésimo primo (1º = 2). Suporta N até 100_000.

   function Prime_Pi (X : Long_Long_Integer) return Long_Long_Integer;
   --  π(x): quantidade de primos menores ou iguais a X.
   --  Suporta X até 10_000_000.

   --  Divisibilidade -----------------------------------------------
   function GCD (A, B : Long_Long_Integer) return Long_Long_Integer;
   function LCM (A, B : Long_Long_Integer) return Long_Long_Integer;
   function Extended_GCD (A, B : Long_Long_Integer) return Bezout_Result;
   --  Devolve GCD, X e Y com A*X + B*Y = GCD (identidade de Bézout).

   function Mod_Inverse (A, Modulus : Long_Long_Integer)
     return Long_Long_Integer;
   --  O inverso de A módulo Modulus. Levanta Constraint_Error
   --  quando A e Modulus não são coprimos.

   --  Funções aritméticas ------------------------------------------
   function Euler_Totient (N : Long_Long_Integer) return Long_Long_Integer;
   --  φ(n): quantidade de inteiros entre 1 e n coprimos com n.

   function Factorize (N : Long_Long_Integer) return Factor_Vectors.Vector;
   --  Fatoração por divisão por tentativa, com primos do crivo.
   --  N precisa ser maior que 1.

   function Divisor_Count (N : Long_Long_Integer) return Long_Long_Integer;
   function Divisor_Sum (N : Long_Long_Integer) return Long_Long_Integer;

   --  Congruências --------------------------------------------------
   function Solve_Congruence
     (A, B, Modulus : Long_Long_Integer) return Congruence_Result;
   --  Resolve a*x ≡ b (mod m). Quando há solução, devolve a menor
   --  solução não negativa e o módulo reduzido m / mdc(a, m).

   function CRT (A1, M1, A2, M2 : Long_Long_Integer) return CRT_Result;
   --  Teorema chinês do resto: x ≡ A1 (mod M1) e x ≡ A2 (mod M2).
   --  M1 e M2 precisam ser coprimos.

   --  RSA didático ---------------------------------------------------
   function RSA_Generate
     (P, Q : Long_Long_Integer) return RSA_Key;
   --  Gera chaves a partir de dois primos distintos P e Q. O
   --  expoente público é 17 quando cabe em φ(n), senão 65537
   --  quando cabe, senão o menor ímpar coprimo com φ(n).

   function RSA_Encrypt
     (Message, E, N : Long_Long_Integer) return Long_Long_Integer;
   function RSA_Decrypt
     (Cipher, D, N : Long_Long_Integer) return Long_Long_Integer;

end Ara308.NumberTheory;
