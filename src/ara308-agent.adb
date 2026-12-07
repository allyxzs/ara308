with Ada.Strings.Fixed;
with Ada.Strings.Maps;
with Ara308.NumberTheory;

package body Ara308.Agent is

   use Ada.Strings.Fixed;
   use Ada.Strings.Maps;
   use Ara308.NumberTheory;

   --  ---------------------------------------------------------- texto

   function Lower (S : String) return String is
   begin
      return Translate (S, Ada.Strings.Maps.To_Mapping
                          ("ABCDEFGHIJKLMNOPQRSTUVWXYZ",
                           "abcdefghijklmnopqrstuvwxyz"));
   end Lower;

   function Trim (S : String) return String is
   begin
      return Trim (S, Ada.Strings.Both);
   end Trim;

   function Has (S, Sub : String) return Boolean is
   begin
      return Index (S, Sub) /= 0;
   end Has;

   function Format_Int (Value : Long_Long_Integer) return String is
   begin
      return Trim (Long_Long_Integer'Image (Value));
   end Format_Int;

   --  ------------------------------------------------------- números

   type Int_Array is array (Positive range <>) of Long_Long_Integer;

   function Parse_Integers (Text : String) return Int_Array is
      Max_Numbers : constant Positive := 64;
      Values : Int_Array (1 .. Max_Numbers);
      Count  : Natural := 0;
      Token  : Unbounded_String;
      Ch     : Character;
   begin
      for I in Text'Range loop
         Ch := Text (I);
         if (Ch in '0' .. '9') or
           (Ch = '-' and Length (Token) = 0)
         then
            Append (Token, Ch);
         else
            if Length (Token) > 0 and then To_String (Token) /= "-" then
               Count := Count + 1;
               Values (Count) := Long_Long_Integer'Value (To_String (Token));
               Token := Null_Unbounded_String;
            elsif Length (Token) > 0 then
               Token := Null_Unbounded_String;
            end if;
         end if;
      end loop;
      if Length (Token) > 0 and then To_String (Token) /= "-" then
         Count := Count + 1;
         Values (Count) := Long_Long_Integer'Value (To_String (Token));
      end if;
      if Count = 0 then
         raise Constraint_Error with "Nenhum número encontrado no pedido.";
      end if;
      return Values (1 .. Count);
   end Parse_Integers;

   function Need (Numbers : Int_Array; Count : Natural) return Int_Array is
   begin
      if Numbers'Length < Count then
         raise Constraint_Error with
           "Faltam números no pedido.";
      end if;
      return Numbers;
   end Need;

   --  ------------------------------------------------------ formatação

   function Join_Integers (Values : Prime_Vectors.Vector) return String is
      Result : Unbounded_String;
   begin
      for I in 1 .. Natural (Values.Length) loop
         if I > 1 then
            Append (Result, ", ");
         end if;
         Append (Result, Format_Int (Values (I)));
      end loop;
      return To_String (Result);
   end Join_Integers;

   function Factor_Text (Factors : Factor_Vectors.Vector) return String is
      Result : Unbounded_String;
   begin
      for I in 1 .. Natural (Factors.Length) loop
         if I > 1 then
            Append (Result, " · ");
         end if;
         Append (Result, Format_Int (Factors (I).Prime));
         if Factors (I).Exponent > 1 then
            Append (Result, "^" & Format_Int (Factors (I).Exponent));
         end if;
      end loop;
      return To_String (Result);
   end Factor_Text;

   function Factor_Latex (Factors : Factor_Vectors.Vector) return String is
      Result : Unbounded_String;
   begin
      for I in 1 .. Natural (Factors.Length) loop
         if I > 1 then
            Append (Result, " \cdot ");
         end if;
         Append (Result, Format_Int (Factors (I).Prime));
         if Factors (I).Exponent > 1 then
            Append (Result, "^{" & Format_Int (Factors (I).Exponent) & "}");
         end if;
      end loop;
      return To_String (Result);
   end Factor_Latex;

   --  -------------------------------------------------------- resultado

   function Make
     (Operation, Prompt, Expression, Answer, Latex : String) return Result
   is
      R : Result;
   begin
      R.Operation := To_Unbounded_String (Operation);
      R.Prompt := To_Unbounded_String (Prompt);
      R.Expression := To_Unbounded_String (Expression);
      R.Answer := To_Unbounded_String (Answer);
      R.Latex := To_Unbounded_String (Latex);
      return R;
   end Make;

   procedure Add_Step (R : in out Result; Step : String) is
   begin
      R.Steps.Append (To_Unbounded_String (Step));
   end Add_Step;

   function Render (R : Result) return String is
      Output : Unbounded_String;
   begin
      Append (Output, "ARA 308 · " & To_String (R.Operation) & ASCII.LF);
      Append (Output, "  Entrada  : " & To_String (R.Expression) & ASCII.LF);
      Append (Output, "  Resultado: " & To_String (R.Answer) & ASCII.LF);
      if not R.Steps.Is_Empty then
         Append (Output, "  Passo a passo:" & ASCII.LF);
         for I in 1 .. Natural (R.Steps.Length) loop
            Append (Output, "    " & Trim (Natural'Image (I)) & ". "
                    & To_String (R.Steps (I)) & ASCII.LF);
         end loop;
      end if;
      Append (Output, "  LaTeX    : " & To_String (R.Latex) & ASCII.LF);
      return To_String (Output);
   end Render;

   --  ------------------------------------------------------- operações

   function Prime_Test (Prompt : String; N : Long_Long_Integer) return Result is
      Prime : constant Boolean := Is_Prime (N);
      R : Result;
   begin
      if Prime then
         R := Make ("Primalidade", Prompt, Format_Int (N) & " é primo?",
                    "Sim, " & Format_Int (N) & " é primo",
                    Format_Int (N) & " \in \mathbb{P}");
         Add_Step (R, "Testo a divisibilidade por primos pequenos.");
         Add_Step (R, "Aplico Miller-Rabin determinístico para 64 bits.");
         Add_Step (R, "Nenhuma base encontrou testemunha de composição.");
      else
         declare
            Factors : constant Factor_Vectors.Vector :=
              (if N > 1 then Factorize (N) else Factor_Vectors.Empty_Vector);
         begin
            R := Make ("Primalidade", Prompt, Format_Int (N) & " é primo?",
                       "Não, " & Format_Int (N) & " não é primo",
                       Format_Int (N) & " \notin \mathbb{P}");
            if N < 2 then
               Add_Step (R, "Primos começam em 2; " & Format_Int (N)
                         & " é menor que 2.");
            elsif N mod 2 = 0 then
               Add_Step (R, Format_Int (N) & " é par e maior que 2.");
            else
               Add_Step (R, "Miller-Rabin encontrou testemunha de composição.");
               Add_Step (R, "Fatoração: " & Format_Int (N) & " = "
                         & Factor_Text (Factors) & ".");
            end if;
         end;
      end if;
      return R;
   end Prime_Test;

   function Solve (Prompt : String) return Result is
      Text : constant String := Trim (Prompt);
      Low  : constant String := Lower (Text);
   begin
      if Text = "" then
         raise Constraint_Error with
           "Escreva um pedido, por exemplo: 'primo 97'.";
      end if;

      --  RSA didático.
      if Has (Low, "rsa") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 3);
            P : constant Long_Long_Integer := Numbers (1);
            Q : constant Long_Long_Integer := Numbers (2);
            Msg : constant Long_Long_Integer := Numbers (3);
            Key : constant RSA_Key := RSA_Generate (P, Q);
            N : constant Long_Long_Integer := Key.N;
            Phi : constant Long_Long_Integer := (P - 1) * (Q - 1);
            R : Result;
         begin
            if Has (Low, "decifrar") or Has (Low, "descript") then
               declare
                  Plain : constant Long_Long_Integer :=
                    RSA_Decrypt (Msg, Key.D, N);
               begin
                  R := Make ("RSA (decifrar)", Prompt,
                             "p = " & Format_Int (P)
                             & ", q = " & Format_Int (Q),
                             Format_Int (Plain),
                             "m = " & Format_Int (Plain));
                  Add_Step (R, "n = p · q = " & Format_Int (N) & ".");
                  Add_Step (R, "φ(n) = (p − 1)(q − 1) = " & Format_Int (Phi) & ".");
                  Add_Step (R, "Chave pública e = " & Format_Int (Key.E)
                            & ", chave privada d = " & Format_Int (Key.D) & ".");
                  Add_Step (R, "m = c^d mod n = " & Format_Int (Msg)
                            & "^" & Format_Int (Key.D) & " mod "
                            & Format_Int (N) & " = " & Format_Int (Plain) & ".");
               end;
            else
               declare
                  Cipher : constant Long_Long_Integer :=
                    RSA_Encrypt (Msg, Key.E, N);
               begin
                  R := Make ("RSA (cifrar)", Prompt,
                             "p = " & Format_Int (P)
                             & ", q = " & Format_Int (Q),
                             Format_Int (Cipher),
                             "c = " & Format_Int (Cipher));
                  Add_Step (R, "n = p · q = " & Format_Int (N) & ".");
                  Add_Step (R, "φ(n) = (p − 1)(q − 1) = " & Format_Int (Phi) & ".");
                  Add_Step (R, "Chave pública e = " & Format_Int (Key.E)
                            & ", chave privada d = " & Format_Int (Key.D) & ".");
                  Add_Step (R, "c = m^e mod n = " & Format_Int (Msg)
                            & "^" & Format_Int (Key.E) & " mod "
                            & Format_Int (N) & " = " & Format_Int (Cipher) & ".");
               end;
            end if;
            return R;
         end;
      end if;

      --  Teorema chinês do resto.
      if Has (Low, "resto chines") or Has (Low, "chinês") or Has (Low, "crt") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 4);
            A1 : constant Long_Long_Integer := Numbers (1);
            M1 : constant Long_Long_Integer := Numbers (2);
            A2 : constant Long_Long_Integer := Numbers (3);
            M2 : constant Long_Long_Integer := Numbers (4);
            Res : constant CRT_Result := CRT (A1, M1, A2, M2);
            R : Result := Make
              ("Teorema chinês do resto", Prompt,
               "x ≡ " & Format_Int (A1) & " (mod " & Format_Int (M1) & "), x ≡ "
               & Format_Int (A2) & " (mod " & Format_Int (M2) & ")",
               "x ≡ " & Format_Int (Res.Solution)
               & " (mod " & Format_Int (Res.Modulus) & ")",
               "x \equiv " & Format_Int (Res.Solution)
               & " \pmod{" & Format_Int (Res.Modulus) & "}");
         begin
            Add_Step (R, "Os módulos são coprimos, então a solução existe e é única módulo "
                      & Format_Int (Res.Modulus) & ".");
            Add_Step (R, "Escrevo x = " & Format_Int (A1) & " + "
                      & Format_Int (M1) & "·t e resolvo para t.");
            Add_Step (R, "A menor solução não negativa é x = "
                      & Format_Int (Res.Solution) & ".");
            return R;
         end;
      end if;

      --  Congruência linear.
      if Has (Low, "congruencia") or Has (Low, "congruência")
        or Has (Low, "congruente")
      then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 3);
            A : constant Long_Long_Integer := Numbers (1);
            B : constant Long_Long_Integer := Numbers (2);
            M : constant Long_Long_Integer := Numbers (3);
            Res : constant Congruence_Result := Solve_Congruence (A, B, M);
            R : Result;
         begin
            if not Res.Has_Solution then
               R := Make ("Congruência linear", Prompt,
                          Format_Int (A) & "x ≡ " & Format_Int (B)
                          & " (mod " & Format_Int (M) & ")",
                          "Sem solução",
                          Format_Int (A) & "x \equiv " & Format_Int (B)
                          & " \pmod{" & Format_Int (M) & "}");
               Add_Step (R, "mdc(" & Format_Int (A) & ", " & Format_Int (M)
                         & ") = " & Format_Int (GCD (A, M))
                         & " não divide " & Format_Int (B) & ".");
               Add_Step (R, "Por isso a congruência não tem solução.");
            else
               R := Make ("Congruência linear", Prompt,
                          Format_Int (A) & "x ≡ " & Format_Int (B)
                          & " (mod " & Format_Int (M) & ")",
                          "x ≡ " & Format_Int (Res.Solution)
                          & " (mod " & Format_Int (Res.Modulus) & ")",
                          "x \equiv " & Format_Int (Res.Solution)
                          & " \pmod{" & Format_Int (Res.Modulus) & "}");
               Add_Step (R, "mdc(" & Format_Int (A) & ", " & Format_Int (M)
                         & ") = " & Format_Int (GCD (A, M)) & ".");
               Add_Step (R, "Divido tudo pelo mdc e inverto o coeficiente de x.");
               Add_Step (R, "A menor solução não negativa é x = "
                         & Format_Int (Res.Solution) & ".");
            end if;
            return R;
         end;
      end if;

      --  Inverso modular.
      if Has (Low, "inverso") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 2);
            A : constant Long_Long_Integer := Numbers (1);
            M : constant Long_Long_Integer := Numbers (2);
            Inv : constant Long_Long_Integer := Mod_Inverse (A, M);
            Bez : constant Bezout_Result := Extended_GCD (A, M);
            R : Result := Make
              ("Inverso modular", Prompt,
               Format_Int (A) & "⁻¹ mod " & Format_Int (M),
               Format_Int (Inv),
               Format_Int (A) & "^{-1} \equiv " & Format_Int (Inv)
               & " \pmod{" & Format_Int (M) & "}");
         begin
            Add_Step (R, "Euclides estendido: " & Format_Int (A) & "·("
                      & Format_Int (Bez.X) & ") + " & Format_Int (M) & "·("
                      & Format_Int (Bez.Y) & ") = 1.");
            Add_Step (R, "O coeficiente de " & Format_Int (A)
                      & " é o inverso, módulo " & Format_Int (M) & ".");
            Add_Step (R, "Conferência: " & Format_Int (A) & " · "
                      & Format_Int (Inv) & " ≡ 1 (mod " & Format_Int (M) & ").");
            return R;
         end;
      end if;

      --  Totiente de Euler.
      if Has (Low, "totiente") or Has (Low, "phi") or Has (Low, "euler") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (1);
            Phi : constant Long_Long_Integer := Euler_Totient (N);
            R : Result := Make
              ("Totiente de Euler", Prompt, "φ(" & Format_Int (N) & ")",
               Format_Int (Phi),
               "\varphi(" & Format_Int (N) & ") = " & Format_Int (Phi));
         begin
            Add_Step (R, "Fatoro " & Format_Int (N) & " = "
                      & Factor_Text (Factorize (N)) & ".");
            Add_Step (R, "Para cada primo p, multiplico por (1 − 1/p).");
            Add_Step (R, "Há " & Format_Int (Phi)
                      & " números entre 1 e " & Format_Int (N)
                      & " coprimos com " & Format_Int (N) & ".");
            return R;
         end;
      end if;

      --  Fatoração.
      if Has (Low, "fatorar") or Has (Low, "fatoracao") or Has (Low, "fatoração") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (1);
            Factors : constant Factor_Vectors.Vector := Factorize (N);
            R : Result := Make
              ("Fatoração", Prompt, Format_Int (N),
               Factor_Text (Factors),
               Format_Int (N) & " = " & Factor_Latex (Factors));
         begin
            Add_Step (R, "Divido por 2 até não dar mais, depois pelos ímpares 3, 5, 7, ...");
            Add_Step (R, "Paro quando o divisor passa da raiz quadrada do resto.");
            return R;
         end;
      end if;

      --  MDC, MMC e Euclides estendido.
      if Has (Low, "mdc") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 2);
            A : constant Long_Long_Integer := Numbers (1);
            B : constant Long_Long_Integer := Numbers (2);
            G : constant Long_Long_Integer := GCD (A, B);
            R : Result := Make
              ("MDC", Prompt,
               "mdc(" & Format_Int (A) & ", " & Format_Int (B) & ")",
               Format_Int (G),
               "\gcd(" & Format_Int (A) & ", " & Format_Int (B) & ") = "
               & Format_Int (G));
         begin
            Add_Step (R, "Aplico o algoritmo de Euclides: divido e tomo o resto até zerar.");
            Add_Step (R, "O último resto não nulo é o mdc: " & Format_Int (G) & ".");
            return R;
         end;
      end if;
      if Has (Low, "mmc") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 2);
            A : constant Long_Long_Integer := Numbers (1);
            B : constant Long_Long_Integer := Numbers (2);
            L : constant Long_Long_Integer := LCM (A, B);
            R : Result := Make
              ("MMC", Prompt,
               "mmc(" & Format_Int (A) & ", " & Format_Int (B) & ")",
               Format_Int (L),
               "\operatorname{lcm}(" & Format_Int (A) & ", "
               & Format_Int (B) & ") = " & Format_Int (L));
         begin
            Add_Step (R, "mmc(a, b) = |a · b| / mdc(a, b).");
            Add_Step (R, "mdc(" & Format_Int (A) & ", " & Format_Int (B)
                      & ") = " & Format_Int (GCD (A, B)) & ".");
            return R;
         end;
      end if;
      if Has (Low, "bezout") or Has (Low, "euclides estendido")
        or Has (Low, "estendido")
      then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 2);
            A : constant Long_Long_Integer := Numbers (1);
            B : constant Long_Long_Integer := Numbers (2);
            Bez : constant Bezout_Result := Extended_GCD (A, B);
            R : Result := Make
              ("Euclides estendido (Bézout)", Prompt,
               Format_Int (A) & "x + " & Format_Int (B) & "y = mdc",
               "mdc = " & Format_Int (Bez.GCD)
               & ", x = " & Format_Int (Bez.X)
               & ", y = " & Format_Int (Bez.Y),
               Format_Int (A) & " \cdot (" & Format_Int (Bez.X) & ") + "
               & Format_Int (B) & " \cdot (" & Format_Int (Bez.Y) & ") = "
               & Format_Int (Bez.GCD));
         begin
            Add_Step (R, "Rodo Euclides guardando os coeficientes de cada resto.");
            Add_Step (R, Format_Int (A) & " · (" & Format_Int (Bez.X) & ") + "
                      & Format_Int (B) & " · (" & Format_Int (Bez.Y) & ") = "
                      & Format_Int (Bez.GCD) & ".");
            return R;
         end;
      end if;

      --  Potência modular.
      if Has (Low, "^") and Has (Low, "mod") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 3);
            Base : constant Long_Long_Integer := Numbers (1);
            Exp  : constant Long_Long_Integer := Numbers (2);
            M    : constant Long_Long_Integer := Numbers (3);
            Val  : constant Long_Long_Integer := Mod_Pow (Base, Exp, M);
            R : Result := Make
              ("Potência modular", Prompt,
               Format_Int (Base) & "^" & Format_Int (Exp)
               & " mod " & Format_Int (M),
               Format_Int (Val),
               Format_Int (Base) & "^{" & Format_Int (Exp) & "} \equiv "
               & Format_Int (Val) & " \pmod{" & Format_Int (M) & "}");
         begin
            Add_Step (R, "Uso exponenciação rápida: elevo ao quadrado e multiplico só quando o bit é 1.");
            Add_Step (R, "Cada multiplicação é feita módulo " & Format_Int (M)
                      & ", sem estourar 64 bits.");
            return R;
         end;
      end if;

      --  Contagem de primos π(x).
      if Has (Low, "quantos primos") or Has (Low, "contagem de primos")
        or Has (Low, "pi de") or Has (Low, "π")
      then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            X : constant Long_Long_Integer := Numbers (Numbers'Last);
            Count : constant Long_Long_Integer := Prime_Pi (X);
            R : Result := Make
              ("Contagem de primos", Prompt, "π(" & Format_Int (X) & ")",
               Format_Int (Count),
               "\pi(" & Format_Int (X) & ") = " & Format_Int (Count));
         begin
            Add_Step (R, "Rodo o crivo de Eratóstenes até " & Format_Int (X) & ".");
            Add_Step (R, "Há " & Format_Int (Count) & " primos menores ou iguais a "
                      & Format_Int (X) & ".");
            return R;
         end;
      end if;

      --  Lista de primos até N.
      if Has (Low, "primos ate") or Has (Low, "primos até") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            Limit : constant Long_Long_Integer := Numbers (Numbers'Last);
            Primes : constant Prime_Vectors.Vector :=
              Sieve (Natural (Limit));
            R : Result;
         begin
            if Natural (Primes.Length) > 100 then
               declare
                  Shown : Prime_Vectors.Vector;
               begin
                  for I in 1 .. 50 loop
                     Shown.Append (Primes (I));
                  end loop;
                  R := Make ("Primos até " & Format_Int (Limit), Prompt,
                             "crivo até " & Format_Int (Limit),
                             Format_Int (Long_Long_Integer (Primes.Length))
                             & " primos: " & Join_Integers (Shown) & ", ...",
                             "\pi(" & Format_Int (Limit) & ") = "
                             & Format_Int (Long_Long_Integer (Primes.Length)));
                  Add_Step (R, "São " & Format_Int (Long_Long_Integer (Primes.Length))
                            & " primos; mostro os 50 primeiros.");
               end;
            else
               R := Make ("Primos até " & Format_Int (Limit), Prompt,
                          "crivo até " & Format_Int (Limit),
                          Join_Integers (Primes),
                          "\pi(" & Format_Int (Limit) & ") = "
                          & Format_Int (Long_Long_Integer (Primes.Length)));
               Add_Step (R, "Marco os múltiplos de cada primo no crivo de Eratóstenes.");
               Add_Step (R, "Sobram " & Format_Int (Long_Long_Integer (Primes.Length))
                         & " primos até " & Format_Int (Limit) & ".");
            end if;
            return R;
         end;
      end if;

      --  Próximo primo.
      if Has (Low, "proximo primo") or Has (Low, "próximo primo") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (Numbers'Last);
            Next : constant Long_Long_Integer := Next_Prime (N);
            R : Result := Make
              ("Próximo primo", Prompt, "depois de " & Format_Int (N),
               Format_Int (Next),
               "p_{next} = " & Format_Int (Next));
         begin
            Add_Step (R, "Testo " & Format_Int (N + 1) & ", "
                      & Format_Int (N + 2) & ", ... com Miller-Rabin.");
            Add_Step (R, "O primeiro primo encontrado é " & Format_Int (Next) & ".");
            return R;
         end;
      end if;

      --  N-ésimo primo.
      if Has (Low, "enesimo primo") or Has (Low, "ésimo primo")
        or Has (Low, "primo numero") or Has (Low, "primo número")
      then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (Numbers'Last);
            P : constant Long_Long_Integer := Nth_Prime (Positive (N));
            R : Result := Make
              ("N-ésimo primo", Prompt,
               "o " & Format_Int (N) & "º primo",
               Format_Int (P),
               "p_{" & Format_Int (N) & "} = " & Format_Int (P));
         begin
            Add_Step (R, "Estimo um limite superior e rodo o crivo até lá.");
            Add_Step (R, "O " & Format_Int (N) & "º primo é "
                      & Format_Int (P) & ".");
            return R;
         end;
      end if;

      --  Divisores.
      if Has (Low, "numero de divisores") or Has (Low, "número de divisores") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (1);
            Count : constant Long_Long_Integer := Divisor_Count (N);
            R : Result := Make
              ("Número de divisores", Prompt, "d(" & Format_Int (N) & ")",
               Format_Int (Count),
               "d(" & Format_Int (N) & ") = " & Format_Int (Count));
         begin
            Add_Step (R, "Fatoro " & Format_Int (N) & " = "
                      & Factor_Text (Factorize (N)) & ".");
            Add_Step (R, "Multiplico cada expoente somado com 1.");
            return R;
         end;
      end if;
      if Has (Low, "soma de divisores") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (1);
            Sum : constant Long_Long_Integer := Divisor_Sum (N);
            R : Result := Make
              ("Soma de divisores", Prompt, "σ(" & Format_Int (N) & ")",
               Format_Int (Sum),
               "\sigma(" & Format_Int (N) & ") = " & Format_Int (Sum));
         begin
            Add_Step (R, "Fatoro " & Format_Int (N) & " = "
                      & Factor_Text (Factorize (N)) & ".");
            Add_Step (R, "Para cada primo, somo 1 + p + p² + ... + p^e e multiplico.");
            return R;
         end;
      end if;
      if Has (Low, "divisores de") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
            N : constant Long_Long_Integer := Numbers (1);
            Count : constant Long_Long_Integer := Divisor_Count (N);
            Sum : constant Long_Long_Integer := Divisor_Sum (N);
            R : Result := Make
              ("Divisores", Prompt, Format_Int (N),
               Format_Int (Count) & " divisores, soma " & Format_Int (Sum),
               "d(" & Format_Int (N) & ") = " & Format_Int (Count)
               & ",\ \sigma(" & Format_Int (N) & ") = " & Format_Int (Sum));
         begin
            Add_Step (R, "Fatoro " & Format_Int (N) & " = "
                      & Factor_Text (Factorize (N)) & ".");
            Add_Step (R, "Número de divisores: " & Format_Int (Count)
                      & "; soma dos divisores: " & Format_Int (Sum) & ".");
            return R;
         end;
      end if;

      --  Teste de primalidade (padrão quando há a palavra "primo").
      if Has (Low, "primo") then
         declare
            Numbers : constant Int_Array := Need (Parse_Integers (Text), 1);
         begin
            return Prime_Test (Prompt, Numbers (1));
         end;
      end if;

      raise Constraint_Error with
        "Não consegui interpretar esse pedido. Tente 'primo 97', " &
        "'mdc de 48 e 180' ou 'fatorar 360'.";

   exception
      when Constraint_Error =>
         raise;
      when others =>
         raise Constraint_Error with
           "Não consegui interpretar esse pedido. Tente 'primo 97', " &
           "'mdc de 48 e 180' ou 'fatorar 360'.";
   end Solve;

end Ara308.Agent;
