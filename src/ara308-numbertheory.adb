with Ada.Numerics.Long_Elementary_Functions;

package body Ara308.NumberTheory is

   use Ada.Numerics.Long_Elementary_Functions;

   --  Adição modular sem overflow: A e B são menores que Modulus, e
   --  o resultado é (A + B) mod Modulus sem nunca somar A + B.
   function Mod_Add (A, B, Modulus : Long_Long_Integer)
     return Long_Long_Integer
   is
   begin
      if A >= Modulus - B then
         return A - (Modulus - B);
      else
         return A + B;
      end if;
   end Mod_Add;

   function Mod_Mul (A, B, Modulus : Long_Long_Integer)
     return Long_Long_Integer
   is
      Result : Long_Long_Integer := 0;
      Base   : Long_Long_Integer;
      Exp    : Long_Long_Integer;
   begin
      if Modulus <= 0 then
         raise Constraint_Error with "O módulo precisa ser positivo";
      end if;
      Base := A mod Modulus;
      Exp := B;
      --  Double-and-add: soma Base a si mesmo e acumula quando o
      --  bit de Exp é 1. Nunca multiplica dois números grandes.
      while Exp > 0 loop
         if Exp mod 2 = 1 then
            Result := Mod_Add (Result, Base, Modulus);
         end if;
         Base := Mod_Add (Base, Base, Modulus);
         Exp := Exp / 2;
      end loop;
      return Result;
   end Mod_Mul;

   function Mod_Pow (Base, Exponent, Modulus : Long_Long_Integer)
     return Long_Long_Integer
   is
      Result : Long_Long_Integer;
      B      : Long_Long_Integer;
      E      : Long_Long_Integer := Exponent;
   begin
      if Modulus <= 0 then
         raise Constraint_Error with "O módulo precisa ser positivo";
      end if;
      if Exponent < 0 then
         raise Constraint_Error with "Expoente negativo não suportado";
      end if;
      Result := 1 mod Modulus;
      B := Base mod Modulus;
      while E > 0 loop
         if E mod 2 = 1 then
            Result := Mod_Mul (Result, B, Modulus);
         end if;
         B := Mod_Mul (B, B, Modulus);
         E := E / 2;
      end loop;
      return Result;
   end Mod_Pow;

   --  Miller-Rabin com uma base: devolve False quando N é composto.
   function Miller_Rabin_Base
     (N, D : Long_Long_Integer; S : Natural; A : Long_Long_Integer)
      return Boolean
   is
      X : Long_Long_Integer := Mod_Pow (A, D, N);
   begin
      if X = 1 or X = N - 1 then
         return True;
      end if;
      for R in 2 .. S loop
         X := Mod_Mul (X, X, N);
         if X = N - 1 then
            return True;
         end if;
      end loop;
      return False;
   end Miller_Rabin_Base;

   function Is_Prime (N : Long_Long_Integer) return Boolean is
      Bases : constant array (Positive range <>) of Long_Long_Integer :=
        (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37);
      D : Long_Long_Integer;
      S : Natural := 0;
   begin
      if N < 2 then
         return False;
      end if;
      for P of Bases loop
         if N = P then
            return True;
         end if;
         if N mod P = 0 then
            return False;
         end if;
      end loop;
      --  Escreve N - 1 = D * 2**S, com D ímpar.
      D := N - 1;
      while D mod 2 = 0 loop
         D := D / 2;
         S := S + 1;
      end loop;
      for A of Bases loop
         if not Miller_Rabin_Base (N, D, S, A) then
            return False;
         end if;
      end loop;
      return True;
   end Is_Prime;

   function Sieve (Limit : Natural) return Prime_Vectors.Vector is
      Result       : Prime_Vectors.Vector;
      Is_Composite : array (0 .. Limit) of Boolean := (others => False);
      Root         : Long_Long_Integer := 1;
   begin
      if Limit < 2 then
         return Result;
      end if;
      while (Root + 1) * (Root + 1) <= Long_Long_Integer (Limit) loop
         Root := Root + 1;
      end loop;
      for I in 2 .. Natural (Root) loop
         if not Is_Composite (I) then
            declare
               J : Long_Long_Integer :=
                 Long_Long_Integer (I) * Long_Long_Integer (I);
            begin
               while J <= Long_Long_Integer (Limit) loop
                  Is_Composite (Natural (J)) := True;
                  J := J + Long_Long_Integer (I);
               end loop;
            end;
         end if;
      end loop;
      for I in 2 .. Limit loop
         if not Is_Composite (I) then
            Result.Append (Long_Long_Integer (I));
         end if;
      end loop;
      return Result;
   end Sieve;

   function Next_Prime (N : Long_Long_Integer) return Long_Long_Integer is
      Candidate : Long_Long_Integer;
   begin
      if N < 2 then
         return 2;
      end if;
      Candidate := N + 1;
      if Candidate mod 2 = 0 then
         if Candidate = 2 then
            return 2;
         end if;
         Candidate := Candidate + 1;
      end if;
      while not Is_Prime (Candidate) loop
         Candidate := Candidate + 2;
      end loop;
      return Candidate;
   end Next_Prime;

   function Nth_Prime (N : Positive) return Long_Long_Integer is
      Bound : Natural;
      Primes : Prime_Vectors.Vector;
   begin
      if N > 100_000 then
         raise Constraint_Error with
           "Só calculo até o 100.000º primo";
      end if;
      if N < 6 then
         Bound := 15;
      else
         --  Limite superior clássico: p_n < n (ln n + ln ln n).
         Bound := Natural
           (Long_Float (N) * (Log (Long_Float (N))
              + Log (Log (Long_Float (N))))) + 10;
      end if;
      Primes := Sieve (Bound);
      if Natural (Primes.Length) < N then
         raise Constraint_Error with "Limite do crivo insuficiente";
      end if;
      return Primes (N);
   end Nth_Prime;

   function Prime_Pi (X : Long_Long_Integer) return Long_Long_Integer is
   begin
      if X < 2 then
         return 0;
      end if;
      if X > 10_000_000 then
         raise Constraint_Error with
           "Só conto primos até 10.000.000";
      end if;
      return Long_Long_Integer (Sieve (Natural (X)).Length);
   end Prime_Pi;

   function GCD (A, B : Long_Long_Integer) return Long_Long_Integer is
      X : Long_Long_Integer := abs (A);
      Y : Long_Long_Integer := abs (B);
      R : Long_Long_Integer;
   begin
      while Y /= 0 loop
         R := X mod Y;
         X := Y;
         Y := R;
      end loop;
      return X;
   end GCD;

   function LCM (A, B : Long_Long_Integer) return Long_Long_Integer is
      G : constant Long_Long_Integer := GCD (A, B);
   begin
      if A = 0 or B = 0 then
         return 0;
      end if;
      if abs (A) / G > Long_Long_Integer'Last / abs (B) then
         raise Constraint_Error with "MMC estoura 64 bits";
      end if;
      return abs (A) / G * abs (B);
   end LCM;

   function Extended_GCD (A, B : Long_Long_Integer) return Bezout_Result is
      Old_R : Long_Long_Integer := abs (A);
      R     : Long_Long_Integer := abs (B);
      Old_S : Long_Long_Integer := 1;
      S     : Long_Long_Integer := 0;
      Old_T : Long_Long_Integer := 0;
      T     : Long_Long_Integer := 1;
      Q     : Long_Long_Integer;
      Temp  : Long_Long_Integer;
   begin
      while R /= 0 loop
         Q := Old_R / R;
         Temp := Old_R - Q * R;
         Old_R := R;
         R := Temp;
         Temp := Old_S - Q * S;
         Old_S := S;
         S := Temp;
         Temp := Old_T - Q * T;
         Old_T := T;
         T := Temp;
      end loop;
      if A < 0 then
         Old_S := -Old_S;
      end if;
      if B < 0 then
         Old_T := -Old_T;
      end if;
      return (GCD => Old_R, X => Old_S, Y => Old_T);
   end Extended_GCD;

   function Mod_Inverse (A, Modulus : Long_Long_Integer)
     return Long_Long_Integer
   is
      Bez : constant Bezout_Result := Extended_GCD (A, Modulus);
   begin
      if Modulus <= 0 then
         raise Constraint_Error with "O módulo precisa ser positivo";
      end if;
      if Bez.GCD /= 1 then
         raise Constraint_Error with
           "Sem inverso: os números não são coprimos";
      end if;
      return Bez.X mod Modulus;
   end Mod_Inverse;

   function Factorize (N : Long_Long_Integer) return Factor_Vectors.Vector is
      Result    : Factor_Vectors.Vector;
      Remaining : Long_Long_Integer := N;
      Count     : Long_Long_Integer;
      D         : Long_Long_Integer := 3;
   begin
      if N <= 1 then
         raise Constraint_Error with
           "Só faturo números maiores que 1";
      end if;
      Count := 0;
      while Remaining mod 2 = 0 loop
         Remaining := Remaining / 2;
         Count := Count + 1;
      end loop;
      if Count > 0 then
         Result.Append ((Prime => 2, Exponent => Count));
      end if;
      --  Testa divisores ímpares até a raiz quadrada do resto.
      --  A comparação D <= Remaining / D evita overflow de D * D.
      while D <= Remaining / D loop
         Count := 0;
         while Remaining mod D = 0 loop
            Remaining := Remaining / D;
            Count := Count + 1;
         end loop;
         if Count > 0 then
            Result.Append ((Prime => D, Exponent => Count));
         end if;
         D := D + 2;
      end loop;
      if Remaining > 1 then
         Result.Append ((Prime => Remaining, Exponent => 1));
      end if;
      return Result;
   end Factorize;

   function Euler_Totient (N : Long_Long_Integer) return Long_Long_Integer is
      Result : Long_Long_Integer;
   begin
      if N <= 0 then
         raise Constraint_Error with
           "O totiente só existe para números positivos";
      end if;
      if N = 1 then
         return 1;
      end if;
      Result := N;
      for F of Factorize (N) loop
         Result := Result / F.Prime * (F.Prime - 1);
      end loop;
      return Result;
   end Euler_Totient;

   function Divisor_Count (N : Long_Long_Integer) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
   begin
      for F of Factorize (N) loop
         Result := Result * (F.Exponent + 1);
      end loop;
      return Result;
   end Divisor_Count;

   function Divisor_Sum (N : Long_Long_Integer) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
      Term   : Long_Long_Integer;
      Power  : Long_Long_Integer;
   begin
      for F of Factorize (N) loop
         --  1 + p + p² + ... + p^e, somado por Horner.
         Power := 1;
         Term := 1;
         for I in 1 .. F.Exponent loop
            Power := Power * F.Prime;
            Term := Term + Power;
         end loop;
         Result := Result * Term;
      end loop;
      return Result;
   end Divisor_Sum;

   function Solve_Congruence
     (A, B, Modulus : Long_Long_Integer) return Congruence_Result
   is
      G : constant Long_Long_Integer := GCD (A, Modulus);
      A_Red : Long_Long_Integer;
      B_Red : Long_Long_Integer;
      M_Red : Long_Long_Integer;
      Inv   : Long_Long_Integer;
   begin
      if Modulus <= 0 then
         raise Constraint_Error with "O módulo precisa ser positivo";
      end if;
      if B mod G /= 0 then
         return (Has_Solution => False, Solution => 0, Modulus => 0);
      end if;
      A_Red := A / G;
      B_Red := B / G;
      M_Red := Modulus / G;
      Inv := Mod_Inverse (A_Red mod M_Red, M_Red);
      return (Has_Solution => True,
              Solution => Mod_Mul (Inv, B_Red mod M_Red, M_Red),
              Modulus  => M_Red);
   end Solve_Congruence;

   function CRT (A1, M1, A2, M2 : Long_Long_Integer) return CRT_Result is
      Modulus : Long_Long_Integer;
      Diff    : Long_Long_Integer;
      T       : Long_Long_Integer;
      X       : Long_Long_Integer;
   begin
      if M1 <= 0 or M2 <= 0 then
         raise Constraint_Error with "Os módulos precisam ser positivos";
      end if;
      if GCD (M1, M2) /= 1 then
         raise Constraint_Error with
           "Os módulos precisam ser coprimos";
      end if;
      if M1 > Long_Long_Integer'Last / M2 then
         raise Constraint_Error with "Módulos grandes demais";
      end if;
      Modulus := M1 * M2;
      Diff := (A2 - A1) mod M2;
      T := Mod_Mul (Diff, Mod_Inverse (M1 mod M2, M2), M2);
      X := ((A1 mod M1) + M1 * T) mod Modulus;
      return (Has_Solution => True, Solution => X, Modulus => Modulus);
   end CRT;

   function RSA_Generate
     (P, Q : Long_Long_Integer) return RSA_Key
   is
      N   : Long_Long_Integer;
      Phi : Long_Long_Integer;
      E   : Long_Long_Integer := 17;
   begin
      if not Is_Prime (P) or not Is_Prime (Q) then
         raise Constraint_Error with
           "P e Q precisam ser primos";
      end if;
      if P = Q then
         raise Constraint_Error with "P e Q precisam ser diferentes";
      end if;
      if P > Long_Long_Integer'Last / Q then
         raise Constraint_Error with "Primos grandes demais";
      end if;
      N := P * Q;
      Phi := (P - 1) * (Q - 1);
      if E >= Phi or else GCD (E, Phi) /= 1 then
         E := 65_537;
         if E >= Phi or else GCD (E, Phi) /= 1 then
            E := 3;
            while GCD (E, Phi) /= 1 loop
               E := E + 2;
            end loop;
         end if;
      end if;
      return (N => N, E => E, D => Mod_Inverse (E, Phi));
   end RSA_Generate;

   function RSA_Encrypt
     (Message, E, N : Long_Long_Integer) return Long_Long_Integer
   is
   begin
      if Message < 0 or Message >= N then
         raise Constraint_Error with
           "A mensagem precisa estar entre 0 e n - 1";
      end if;
      return Mod_Pow (Message, E, N);
   end RSA_Encrypt;

   function RSA_Decrypt
     (Cipher, D, N : Long_Long_Integer) return Long_Long_Integer
   is
   begin
      if Cipher < 0 or Cipher >= N then
         raise Constraint_Error with
           "O cifrado precisa estar entre 0 e n - 1";
      end if;
      return Mod_Pow (Cipher, D, N);
   end RSA_Decrypt;

end Ara308.NumberTheory;
