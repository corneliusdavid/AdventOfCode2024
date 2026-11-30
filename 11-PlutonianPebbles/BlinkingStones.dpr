program BlinkingStones;
(* as: BlinkingStones.exe, a Windows console app
 * in: Delphi 12.3
 * on: December, 2024/2026
 * by: David Cornelius
 * to: Solve Day 11 of Advent of Code, 2024 (https://adventofcode.com/2024/day/11)
 *)

{$APPTYPE CONSOLE}
{.$DEFINE SAMPLE}

{$R *.res}

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  System.IOUtils,
  System.Math,
  System.StrUtils,
  System.Threading,
  System.Console,
  uAoCCommon in '..\uAoCCommon.pas';

procedure GenerateAnswer(const InputLines: TArray<string>);

  function StoneCount(const Iterations: Integer; const Number: UInt64): UInt64;

    procedure AddStones(Stones: TDictionary<UInt64, UInt64>; const Num, Qty: UInt64);
    var
      Existing: UInt64;
    begin
      if not Stones.TryGetValue(Num, Existing) then
        Existing := 0;
      Stones.AddOrSetValue(Num, Existing + Qty);
    end;

  var
    Current, Next, Temp: TDictionary<UInt64, UInt64>;
  begin
    Next := nil;
    Current := TDictionary<UInt64, UInt64>.Create;
    try
      Next := TDictionary<UInt64, UInt64>.Create;
      Current.Add(Number, 1);

      for var Blink := 1 to Iterations do begin
        Next.Clear;

        for var Stone in Current do
          if Stone.Key = 0 then
            AddStones(Next, 1, Stone.Value)
          else begin
            var NumStr := Stone.Key.ToString;
            if Odd(NumStr.Length) then
              AddStones(Next, Stone.Key * 2024, Stone.Value)
            else begin
              var Half := NumStr.Length div 2;
              AddStones(Next, StrToUInt64(LeftStr(NumStr, Half)), Stone.Value);
              AddStones(Next, StrToUInt64(RightStr(NumStr, Half)), Stone.Value);
            end;
          end;

        // the stones just produced become the input to the next blink
        Temp := Current;
        Current := Next;
        Next := Temp;
      end;

      Result := 0;
      for var Qty in Current.Values do
        Result := Result + Qty;
    finally
      Next.Free;
      Current.Free;
    end;
  end;

const
  MAX_BLINKS_P1 = 25;  // Part 1
  MAX_BLINKS_P2 = 75;  // Part 2
var
  OrigStones: TStringList;
  TotalStoneCount1: UInt64;
  TotalStoneCount2: UInt64;
begin
  TotalStoneCount1 := 0;
  TotalStoneCount2 := 0;
  OrigStones := TStringList.Create;
  try
    OrigStones.CommaText := InputLines[0];

    for var i := 0 to OrigStones.Count - 1 do begin
      {$IFDEF DEBUG}
      Writeln('Processing ', OrigStones[i], ' ... ');
      {$ENDIF}
      TotalStoneCount1 := TotalStoneCount1 + StoneCount(MAX_BLINKS_P1, StrToUInt64(OrigStones[i]));
      TotalStoneCount2 := TotalStoneCount2 + StoneCount(MAX_BLINKS_P2, StrToUInt64(OrigStones[i]));
    end;

    AoCSolution(Format('After blinking %d times,', [MAX_BLINKS_P1]),
                Format('there are %d stones.', [TotalStoneCount1]));
    AoCSolution(Format('After blinking %d times,', [MAX_BLINKS_P2]),
                Format('there are %d stones.', [TotalStoneCount2]));
  finally
    OrigStones.Free;
  end;
end;

function ParentPath: string;
begin
  // executables are created in a .\$(Platform)\$(Config) folder, so look two parents up for files
  Result := '..' + TPath.DirectorySeparatorChar + '..';
end;

begin
  AoCHeader('11', 'adventofcode.com/2024/day/11');

  {$IFDEF SAMPLE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input-sm.txt')));
  {$ELSE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input.txt')));
  {$ENDIF}

  {$IFDEF DEBUG}
  Console.ReadLine;
  {$ENDIF}
end.
