program ResonantCollinearity;
(* as: ResonantCollinearity.exe, a Windows console app
 * in: Delphi 12.3
 * on: December, 2026
 * by: David Cornelius
 * to: Solve Day 8 of Advent of Code, 2024 (https://adventofcode.com/2024/day/8)
 *)

{$APPTYPE CONSOLE}
{.$DEFINE Sample}

{$R *.res}

uses
  System.SysUtils,
  System.Types,
  System.Generics.Collections,
  System.Classes,
  System.IOUtils,
  System.Math,
  System.StrUtils,
  System.Console,
  uAoCCommon in '..\uAoCCommon.pas';


procedure GenerateAnswer(const InputLines: TArray<string>);
type
  AntennaType = TObjectDictionary<Char, TList<TPoint>>;
var
  Antennas: AntennaType;
  PointList: TList<TPoint>;
  AntiNodeMap: array of array of Boolean;
  AntiNodeCount: Integer;

  function Mark(const ANode: TPoint): Boolean;
  begin
    Result := (ANode.X >= 0) and (ANode.X < Length(AntiNodeMap)) and
              (ANode.Y >= 0) and (ANode.Y < Length(AntiNodemap[0]));
    if Result then
      AntiNodeMap[ANode.X, ANode.Y] := True;
  end;

begin
  {$IFDEF DEBUG}
  Writeln(Format('There are %d lines in the input file', [Length(InputLines)]));
  {$ENDIF}

  Antennas := TObjectDictionary<Char, TList<TPoint>>.Create([doOwnsValues]);
  try
    // process each line and count all antennas
    for var i := 0 to Length(InputLines) - 1 do begin
      var CurrLine := InputLines[i];

      for var c := 1 to CurrLine.Length do begin
        if CurrLine[c] <> '.' then begin
          if not Antennas.TryGetValue(CurrLine[c], PointList) then begin
            PointList := TList<TPoint>.Create;
            Antennas.Add(CurrLine[c], PointList);
          end;
          PointList.Add(TPoint.Create(c-1, i)); // 0-based x index
        end;
      end;
    end;

    {$IFDEF DEBUG}
    Writeln('Unique Antennas: ', Antennas.Count);
    for var a in Antennas do
      Writeln('  ', a.Key, ': ', a.Value.Count, ' points');
    {$ENDIF}

    // create anit-node map
    SetLength(AntiNodeMap, InputLines[0].Length);      // X: columns
    for var x := 0 to Length(AntiNodeMap) - 1 do
      SetLength(AntiNodeMap[x], Length(InputLines));   // Y: rows

    // calculate anti-nodes for part 1
    for var ALocations in Antennas.Values do
      for var y := 0 to ALocations.Count - 2 do
        for var x := y + 1 to ALocations.Count - 1 do
        begin
          var D := ALocations[x] - ALocations[y];  // TPoint supports subtraction
          Mark(ALocations[y] - D);
          Mark(ALocations[x] + D);
        end;

    // count anti nodes for part 1
    AntiNodeCount := 0;
    for var x := 0 to Length(AntiNodeMap) - 1 do
      for var y := 0 to Length(AntiNodeMap[x]) - 1 do
        if AntiNodeMap[x, y] then begin
          Inc(AntiNodeCount);
          {$IFDEF DEBUG}
          Writeln(Format('Antinode at %d,%d', [x, y]));
          {$ENDIF}
        end;

    AoCSolution('Part 1:', Format('There are %d antinodes', [AntiNodeCount]));

    // calculate anti-nodes for part 2
    for var ALocations in Antennas.Values do
      for var y := 0 to ALocations.Count - 2 do
        for var x := y + 1 to ALocations.Count - 1 do
        begin
          var D := ALocations[x] - ALocations[y];
          var P := ALocations[x];
          while Mark(P) do
            P := P - D;
          P := ALocations[y];
          while Mark(P) do
            P := P + D;
        end;

    // count anti nodes for part 2
    AntiNodeCount := 0;
    for var x := 0 to Length(AntiNodeMap) - 1 do
      for var y := 0 to Length(AntiNodeMap[x]) - 1 do
        if AntiNodeMap[x, y] then begin
          Inc(AntiNodeCount);
          {$IFDEF DEBUG}
          Writeln(Format('Antinode at %d,%d', [x, y]));
          {$ENDIF}
        end;

    AoCSolution('Part 2:', Format('There are %d antinodes', [AntiNodeCount]));

  finally
    Antennas.Free;
  end;

end;

function ParentPath: string;
begin
  // executables are created in a .\$(Platform)\$(Config) folder, so look two parents up for files
  Result := '..' + TPath.DirectorySeparatorChar + '..';
end;

begin
  AoCHeader('8', 'adventofcode.com/2024/day/8');

  {$IFDEF SAMPLE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input-sm.txt')));
  {$ELSE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input.txt')));
  {$ENDIF}

  {$IFDEF DEBUG}
  Console.ReadLine;
  {$ENDIF}
end.
