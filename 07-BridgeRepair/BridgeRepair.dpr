program BridgeRepair;
(* as: BridgeRepair.exe, a Windows console app
 * in: Delphi 12.2
 * on: December, 2024
 * by: David Cornelius
 * to: Solve Day 7 of Advent of Code, 2024 (https://adventofcode.com/2024/day/7)
 *)

{$APPTYPE CONSOLE}
{.$DEFINE Sample}
{$DEFINE SHOWWORK}

{$R *.res}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.Math,
  System.StrUtils,
  System.Console,
  RegularExpressions,
  uAoCCommon in '..\uAoCCommon.pas';

procedure GenerateAnswer(const InputLines: TArray<string>);

  function StrsToNums(const NumStr: string): TArray<Int64>;
  var
    NumList: TStringList;
  begin
    NumList := TStringList.Create;
    try
      NumList.CommaText := NumStr;
      SetLength(Result, NumList.Count);
      for var n := 0 to NumList.Count - 1 do
        Result[n] := NumList[n].ToInt64;
    finally
      NumList.Free;
    end;
  end;

  // Brute-force search for a combination of operators that makes the equation true.
  // BaseNum is how many operators to try: 2 uses + and *, 3 adds || (concatenation).
  //
  // N numbers have N-1 gaps between them and each gap can hold one of BaseNum operators, so
  // there are BaseNum^(N-1) possible equations. Counting from 0 to BaseNum^(N-1)-1 visits every
  // one of them if each base-BaseNum digit of the counter selects the operator for one gap:
  // 0 = +, 1 = *, 2 = ||.
  //
  // For example, in base 2, 3267: 81 40 27 has 2 gaps and 4 permutations:
  //   perm  binary  equation            result
  //     0     00    81 + 40 + 27          148
  //     1     01    81 * 40 + 27         3267  <-- match
  //     2     10    81 + 40 * 27         3267  <-- also a match, never tried
  //     3     11    81 * 40 * 27        87480
  // The lowest digit is the left-most gap and equations are evaluated strictly left to right
  // with no operator precedence, which is why the running total can be updated one number
  // at a time.
  //
  // None of the operators can make the total smaller (the input has no zeros), so a permutation
  // is abandoned as soon as it passes CheckAnswer. That also stops || from overflowing Int64.
  //
  // Returns the first equation found that equals CheckAnswer (as text, for showing the work),
  // or an empty string if no combination of operators works.
  function CheckForGoodEq(const NumList: TArray<Int64>; const BaseNum: single; const CheckAnswer: Int64): string;
  var
    TestAnswer: Int64;
  begin
    Result := EmptyStr;

    // number of permutations rises exponentially based on how many numbers we have
    var TotalPerms := Round(IntPower(BaseNum, Length(NumList)-1));

    for var perm := 0 to TotalPerms-1 do begin
      // initialize check answer for this permutation of operators
      TestAnswer := NumList[0];
      var GoodEq := CheckAnswer.ToString + ' = ' + TestAnswer.ToString;

      // the digits of the current permutation (perm) in base BaseNum determine the operators used
      var bitperm := perm;
      for var bit := 1 to Length(NumList) - 1 do begin
        case (bitperm mod Trunc(BaseNum)) of
          0: begin
            TestAnswer := TestAnswer + NumList[bit];
            GoodEq := GoodEq + ' + ' + NumList[bit].ToString;
          end;
          1: begin
            TestAnswer := TestAnswer * NumList[bit];
            GoodEq := GoodEq + ' * ' + NumList[bit].ToString;
          end;
          2: begin
            TestAnswer := (TestAnswer.ToString + NumList[bit].ToString).ToInt64;
            GoodEq := GoodEq + ' || ' + NumList[bit].ToString;
          end;
        end;
        bitperm := bitperm div Trunc(BaseNum);

        if TestAnswer > CheckAnswer then
          Break;
      end;

      if TestAnswer = CheckAnswer then begin
        Result := GoodEq;
        Break;
      end;
    end;
  end;

var
  EqAns: Int64;
  Numbers: TArray<Int64>;
  EquationsCorrect: Integer;
  AllEquationsCorrect: Integer;
  TotalEqAnswers: Int64;
  TotalAllEqAnswers: Int64;
begin
  EquationsCorrect := 0;
  AllEquationsCorrect := 0;
  TotalEqAnswers := 0;
  TotalAllEqAnswers := 0;

  // process each line
  for var row := 0 to Length(InputLines) - 1 do begin
    var CurrLine := Trim(InputLines[row]);
    if not CurrLine.IsEmpty then begin
      var CPos := Pos(':', CurrLine);
      if CPos > 0 then begin
        // save the equation answer
        EqAns := StrToInt64(LeftStr(CurrLine, CPos - 1));
        CurrLine := Trim(Copy(CurrLine, CPos + 1, CurrLine.Length));
        // parse the rest of the line into a number array
        Numbers := StrsToNums(CurrLine);

        var GoodEq := CheckForGoodEq(Numbers, 2.0, EqAns);
        if GoodEq.IsEmpty then begin
          // not solvable with + and * alone, so try again with concatenation as well
          GoodEq := CheckForGoodEq(Numbers, 3.0, EqAns);
          if not GoodEq.IsEmpty then begin
            Inc(AllEquationsCorrect);
            TotalAllEqAnswers := TotalAllEqAnswers + EqAns;
            {$IFDEF SHOWWORK}
            Writeln('Good equation with concatenation: ' + GoodEq);
            {$ENDIF}
          end;
        end else begin
          Inc(EquationsCorrect);
          TotalEqAnswers := TotalEqAnswers + EqAns;
          // anything solved with + and * also counts for part 2
          Inc(AllEquationsCorrect);
          TotalAllEqAnswers := TotalAllEqAnswers + EqAns;
          {$IFDEF SHOWWORK}
          Writeln('Good equation: ' + GoodEq);
          {$ENDIF}
        end;
      end;
    end;
  end;

  Console.WriteLine(Format('There are %d equations in the input file,', [Length(InputLines)]));
  AoCSolution('Part 1 - using only + and *,', Format('%d can be true for a sum total of %d.',
               [EquationsCorrect, TotalEqAnswers]));
  AoCSolution('Part 2 - using + and * and ||,', Format('%d can be true for a sum total of %d.',
               [AllEquationsCorrect, TotalAllEqAnswers]));
end;

function ParentPath: string;
begin
  // executables are created in a .\$(Platform)\$(Config) folder, so look two parents up for files
  Result := '..' + TPath.DirectorySeparatorChar + '..';
end;

begin
  AoCHeader('7', 'adventofcode.com/2024/day/7');

  {$IFDEF Sample}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input-sm.txt')));
  {$ELSE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input.txt')));
  {$ENDIF}

  {$IFDEF DEBUG}
  Console.ReadLine;
  {$ENDIF}
end.
