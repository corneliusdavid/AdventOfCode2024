program DiskFragmenter;
(* as: DiskFragmenter.exe, a Windows console app
 * in: Delphi 12.3
 * on: December, 2024/2026
 * by: David Cornelius
 * to: Solve Day 9 of Advent of Code, 2024 (https://adventofcode.com/2024/day/9)
 *)

{$APPTYPE CONSOLE}
{.$DEFINE SAMPLE}

{$R *.res}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.Math,
  System.StrUtils,
  System.Console,
  uAoCCommon in '..\uAoCCommon.pas';

procedure GenerateAnswer(const InputLines: TArray<string>);
var
  BlockIDs: TArray<Integer>;
  TotalBlocks: Int64;

  procedure AllocateBlockArray(const BlockStr: string);
  begin
    TotalBlocks := 0;
    for var i := 1 to BlockStr.Length do
      TotalBlocks := TotalBlocks + StrToInt64(BlockStr[i]);
    SetLength(BlockIDs, TotalBlocks);
  end;

  procedure BuildDiskBlockMap(const CurrLine: string);
  begin
    var FileID := 0;
    var CurrBlkPtr := 0;

    // build a map of the disk blocks
    for var i := 1 to CurrLine.Length do begin
      // get the length of the current block
      var blklen := StrToInt(CurrLine[i]);
      // map out the array of blocks and blank space
      for var j := 1 to blklen do
        // each number alternates between file size and empty space
        if Odd(i) then
          BlockIDs[CurrBlkPtr+j-1] := FileID
        else
          BlockIDs[CurrBlkPtr+j-1] := -1;

      // if we mapped a file, increment the file ID
      if Odd(i) then
        Inc(FileID);

      // go to the next space in our block array
      CurrBlkPtr := CurrBlkPtr + blklen;
    end;
  end;

  procedure WriteDiskMap;
  const
    MAX_LINE_LEN = 50;
  var
    i: Int64;
  begin
    for i := 0 to Length(BlockIDs) - 1 do begin
      if BlockIDs[i] = -1 then
        Write('.')
      else begin
        Write(RightStr(UIntToStr(BlockIDs[i]), 1));
      end;
      if i+1 mod MAX_LINE_LEN = 0 then
        Writeln;
    end;
    Writeln;
  end;

  function FindFirstUnusedBlockID: Int64;
  var
    i: Int64;
  begin
    Result := 0;
    for i := 0 to Length(BlockIDs) do
      if BlockIDs[i] = -1 then begin
        Result := i;
        Break;
      end;
  end;

  function FindFirstUnusedSpace(const MaxBlockID: Int64; const SpaceNeeded: Integer): Int64;
  var
    i, j: Int64;
    CheckSpace: Integer;
  begin
    Result := -1;

    for i := 0 to MaxBlockID do begin
      if BlockIDs[i] = -1 then begin
        // is there enough space here?
        CheckSpace := 1;
        for j := i+1 to MaxBlockID do begin
          if BlockIDs[j] = -1 then
            Inc(CheckSpace)
          else
            Break;
        end;
        if CheckSpace >= SpaceNeeded then begin
          Result := i;
          Exit;
        end;
      end;
    end;
  end;

  procedure DefragDiskPartials;
  var
    blk: Int64;
    FirstEmptyBlk: Int64;
  begin
    for blk := Length(BlockIDs) - 1 downto 0 do begin
       if BlockIDs[blk] <> -1 then begin
         FirstEmptyBlk := FindFirstUnusedBlockID;
         if FirstEmptyBlk > blk then
           Break;
         BlockIDs[FirstEmptyBlk] := BlockIDs[blk];
         BlockIDs[blk] := -1;
         {$IFDEF DEBUG}
         {$IFDEF SAMPLE}
         WriteDiskMap;
         {$ENDIF}
         {$ENDIF}
       end;
    end;
  end;

  procedure DefragDiskWholes;
  var
    blk: Int64;
    TmpBlk: Int64;
    CurrID: Integer;
    BlkLength: Integer;
    FirstEmptyBlk: Int64;
  begin
    {$IFDEF DEBUG}
    {$IFDEF SAMPLE}
    Writeln;
    {$ENDIF}
    {$ENDIF}

    blk := Length(BlockIDs) - 1;
    while blk > 0 do begin
      if BlockIDs[blk] <> -1 then begin
        // get length of current block found
        BlkLength := 1;
        CurrID := BlockIDs[blk];
        TmpBlk := blk;
        repeat
          Dec(TmpBlk);
        until (TmpBlk < 0) or (BlockIDs[TmpBlk] <> CurrID);
        BlkLength := blk - TmpBlk;

        // find first empty space that can hold this
        FirstEmptyBlk := FindFirstUnusedSpace(blk, BlkLength);
        if FirstEmptyBlk >= 0 then begin
          // space enough, move this ID
          for var m := 0 to BlkLength - 1 do begin
            BlockIDs[FirstEmptyBlk + m] := BlockIDs[blk - m];
            BlockIDs[blk - m] := -1;
          end;
        end;
        // set search of next block where we ended this one
        blk := TmpBlk;
      end else
        Dec(blk);

      {$IFDEF DEBUG}
      {$IFDEF SAMPLE}
      WriteDiskMap;
      {$ENDIF}
      {$ENDIF}
    end;
  end;

  function GetDiskCheckSum: Int64;
  var
    i: Int64;
  begin
    Result := 0;
    for i := 0 to Length(BlockIDs) - 1 do
    begin
      if BlockIDs[i] > -1 then
        Result := Result + i * BlockIDs[i];
    end;
  end;

begin
  var CurrLine := InputLines[0];

  AllocateBlockArray(CurrLine);

  BuildDiskBlockMap(CurrLine);

  {$IFDEF DEBUG}
  {$IFDEF SAMPLE}
  Writeln('Before defragmentation...');
  WriteDiskMap;
  {$ENDIF}
  {$ENDIF}

  DefragDiskPartials;
  var CheckSumPartials := GetDiskCheckSum;

  {$IFDEF DEBUG}
  {$IFDEF SAMPLE}
  Writeln('After defragmentation of partials ...');
  WriteDiskMap;
  {$ENDIF}
  {$ENDIF}

  BuildDiskBlockMap(CurrLine);
  DefragDiskWholes;
  var CheckSumWholes := GetDiskCheckSum;

  {$IFDEF DEBUG}
  {$IFDEF SAMPLE}
  Writeln('After defragmentation of wholes ...');
  WriteDiskMap;
  {$ENDIF}
  {$ENDIF}

  Writeln(Format('There are %d characters in the input file that map out %d blocks;',
                     [Length(InputLines[0]), Length(BlockIDs)]));
  AoCSolution('Using partial file defragmentation, the checksum is:', CheckSumPartials.ToString);
  AoCSolution('Using whole file defragmentation, the checksum is:', CheckSumWholes.ToString);
end;

function ParentPath: string;
begin
  // executables are created in a .\$(Platform)\$(Config) folder, so look two parents up for files
  Result := '..' + TPath.DirectorySeparatorChar + '..';
end;

begin
  AoCHeader('9', 'adventofcode.com/2024/day/9');

  {$IFDEF SAMPLE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input-sm.txt')));
  {$ELSE}
  GenerateAnswer(TFile.ReadAllLines(TPath.Combine(ParentPath, 'input.txt')));
  {$ENDIF}

  {$IFDEF DEBUG}
  Console.ReadLine;
  {$ENDIF}
end.
