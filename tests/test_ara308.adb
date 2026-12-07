--  Testes do ARA 308 (harness próprio, sem dependências).
--  Compila com: make test

with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara308.Agent;
with Ara308.NumberTheory;

procedure Test_Ara308 is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;
   use Ara308.Agent;
   use Ara308.NumberTheory;

   Passed : Natural := 0;
   Failed : Natural := 0;

   procedure Check (Name : String; Condition : Boolean) is
   begin
      if Condition then
         Passed := Passed + 1;
         Put_Line ("ok - " & Name);
      else
         Failed := Failed + 1;
         Put_Line ("FALHOU - " & Name);
      end if;
   end Check;

   function Answer (Prompt : String) return String is
   begin
      return To_String (Solve (Prompt).Answer);
   end Answer;

begin
   Put_Line ("ARA 308 — testes");

   --  Primalidade
   Check ("97 é primo", Is_Prime (97));
   Check ("2 é primo", Is_Prime (2));
   Check ("1 não é primo", not Is_Prime (1));
   Check ("100 não é primo", not Is_Prime (100));
   Check ("561 (Carmichael) não é primo", not Is_Prime (561));
   Check ("2_147_483_647 (Mersenne) é primo", Is_Prime (2_147_483_647));
   Check ("9_223_372_036_854_775_783 é primo",
          Is_Prime (9_223_372_036_854_775_783));
   Check ("9_223_372_036_854_775_807 não é primo",
          not Is_Prime (9_223_372_036_854_775_807));

   --  Crivo e contagem
   Check ("primos até 10 = 4", Prime_Pi (10) = 4);
   Check ("primos até 100 = 25", Prime_Pi (100) = 25);
   Check ("primos até 1000 = 168", Prime_Pi (1000) = 168);
   Check ("próximo primo de 100 = 101", Next_Prime (100) = 101);
   Check ("10º primo = 29", Nth_Prime (10) = 29);
   Check ("100º primo = 541", Nth_Prime (100) = 541);
   Check ("crivo até 30 tem 10 primos",
          Natural (Sieve (30).Length) = 10);

   --  MDC, MMC e Bézout
   Check ("mdc(48, 180) = 12", GCD (48, 180) = 12);
   Check ("mmc(12, 18) = 36", LCM (12, 18) = 36);
   Check ("bezout(240, 46): mdc = 2",
          Extended_GCD (240, 46).GCD = 2);
   Check ("bezout(240, 46): 240x + 46y = 2",
          240 * Extended_GCD (240, 46).X
          + 46 * Extended_GCD (240, 46).Y = 2);

   --  Modular
   Check ("inverso de 3 mod 11 = 4", Mod_Inverse (3, 11) = 4);
   Check ("2^10 mod 1000 = 24", Mod_Pow (2, 10, 1000) = 24);
   Check ("3^5 mod 7 = 5", Mod_Pow (3, 5, 7) = 5);
   Check ("totiente de 36 = 12", Euler_Totient (36) = 12);
   Check ("totiente de 97 = 96", Euler_Totient (97) = 96);

   --  Fatoração e divisores
   Check ("fatorar 360 = 2^3 · 3^2 · 5",
          Natural (Factorize (360).Length) = 3
          and Factorize (360) (1).Prime = 2
          and Factorize (360) (1).Exponent = 3
          and Factorize (360) (2).Prime = 3
          and Factorize (360) (2).Exponent = 2
          and Factorize (360) (3).Prime = 5);
   Check ("divisores de 36 = 9", Divisor_Count (36) = 9);
   Check ("soma de divisores de 36 = 91", Divisor_Sum (36) = 91);

   --  Congruências e CRT
   Check ("3x ≡ 6 (mod 9) tem solução x ≡ 2 (mod 3)",
          Solve_Congruence (3, 6, 9).Has_Solution
          and Solve_Congruence (3, 6, 9).Solution = 2
          and Solve_Congruence (3, 6, 9).Modulus = 3);
   Check ("2x ≡ 1 (mod 4) não tem solução",
          not Solve_Congruence (2, 1, 4).Has_Solution);
   Check ("CRT: x ≡ 2 (mod 3), x ≡ 3 (mod 5) → x ≡ 8 (mod 15)",
          CRT (2, 3, 3, 5).Has_Solution
          and CRT (2, 3, 3, 5).Solution = 8
          and CRT (2, 3, 3, 5).Modulus = 15);

   --  RSA didático (exemplo clássico p=61, q=53)
   declare
      Key : constant Ara308.RSA_Key := RSA_Generate (61, 53);
   begin
      Check ("RSA: n = 3233", Key.N = 3233);
      Check ("RSA: e = 17", Key.E = 17);
      Check ("RSA: d = 2753", Key.D = 2753);
      Check ("RSA: cifrar 42 = 2557",
             RSA_Encrypt (42, Key.E, Key.N) = 2557);
      Check ("RSA: decifrar 2557 = 42",
             RSA_Decrypt (2557, Key.D, Key.N) = 42);
   end;

   --  O agente, de ponta a ponta (pedidos em português)
   Check ("agente: primo 97",
          Answer ("primo 97") = "Sim, 97 é primo");
   Check ("agente: mdc de 48 e 180",
          Answer ("mdc de 48 e 180") = "12");
   Check ("agente: totiente de 36",
          Answer ("totiente de 36") = "12");
   Check ("agente: fatorar 360",
          Answer ("fatorar 360") = "2^3 · 3^2 · 5");
   Check ("agente: inverso de 3 mod 11",
          Answer ("inverso de 3 mod 11") = "4");
   Check ("agente: rsa cifrar 42",
          Answer ("rsa com p 61 e q 53 cifrar 42") = "2557");
   Check ("agente: rsa decifrar 2557",
          Answer ("rsa com p 61 e q 53 decifrar 2557") = "42");
   Check ("agente: quantos primos ate 100",
          Answer ("quantos primos ate 100") = "25");

   declare
      R : constant Ara308.Agent.Result := Solve ("primo 97");
   begin
      Check ("agente: resposta tem passos",
             Natural (R.Steps.Length) > 0);
      Check ("agente: resposta tem latex",
             To_String (R.Latex)'Length > 0);
   end;

   New_Line;
   Put_Line ("Passaram:" & Natural'Image (Passed)
             & "  Falharam:" & Natural'Image (Failed));
   if Failed > 0 then
      raise Program_Error with "testes falharam";
   end if;
end Test_Ara308;
