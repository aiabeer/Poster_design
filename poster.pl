/* 

How to run the program: 

Run the code on macOS:
1. Open the terminal.
2. Navigate to the directory with `poster.pl` and `io.pl`.
3. Start Prolog with `swipl` and load the program using `[poster].`.
4. Run the `run.` predicate to generate the HTML layout.

Run the code on Windows:
1. Open the Prolog terminal.
2. Navigate to the folder containing the Prolog files using `cd/1`.
3. Load the program with `[poster].`.
4. Execute the `run.` predicate.

Please note that if you want to run this code with any other poster file you must change it here in the run preidicate:
I used spec.poster as it was provided 
input('spec.poster', Atoms),

** this prolog program works only if it is in same folder with  the following files: 
io.pl 
spec.poster 
lava.jpg
volcano_locations.png

and it is generating the html file called volcano.html


*/
:- use_module([io, library(clpfd),library(lists)]).
 
% Parses a list of atoms into a list of asset information using DCG.
% - Asset_list: Output list of parsed asset information.
% - Atoms: Input list of atoms to be parsed.
atoms_list([]) --> [].
atoms_list([Current_asset| Next_asset]) --> asset(Current_asset),atoms_list(Next_asset).

% asset(-Asset_information)
% Parses a single asset's information.
% - Asset_information: Output list containing asset name and its associated properties.
asset([Poster | Poster_info]) --> [Poster], [:], asset_information(Poster_info).
asset([Asset_name | Asset_information]) --> ['\n'], [Asset_name], [:], asset_information(Asset_information).

% we define a dcg predicate as asset_information which calls another recursive predicate as specifications_list.
% asset_information(-Asset_information)
% Parses detailed information about an asset.
% - Asset_information: Output list of property specifications for the asset.
asset_information(Asset_information) --> specifications_list(Asset_information).

% extract_dimensions(-Dimensions)
% Extracts dimensions in the format row x column.
extract_dimensions(row_x_column(Row_int,Colum_int)) --> 
    [Row_X_Column], 
    {atomic_list_concat([Row,Column], 'x', Row_X_Column)},
    {atom_number(Row, Row_int), Row_int>0},
    {atom_number(Column, Colum_int), Colum_int>0}.

% extract_filename(-File_name)
% Extracts a valid filename with an HTML extension.
extract_filename(filename(File_name)) --> 
    ['"'], [File_name], 
    ['"'],
    {atomic_list_concat([_, Extension], '.', File_name), Extension = 'html'} .

% extract_position(-Position)
% Extracts a valid position value.
extract_position(position(Position)) --> [Position], 
    {member(Position, ['top-edge', 'bottom-edge', 'left-edge', 'right-edge', 'top-left', 'top-right', 'bottom-left', 'bottom-right'])}.


% extract_width(-Width)
% Extracts a valid width as a percentage or absolute value.
extract_width(width_percentage(Width_int)) --> 
    [Width_Percentage], 
    {atom_concat(Width, '%', Width_Percentage), atom_number(Width, Width_int), Width_int>0, Width_int<101}.

extract_width(widthAbsolute(Width_int)) --> 
    [Width], 
    {atom_number(Width, Width_int), Width_int>0}.

% extract_height(-Height)
% Extracts a valid height as a percentage or absolute value.
extract_height(height_percentage(Height_int)) --> 
    [Height_percentage], 
    {atom_concat(Height,'%', Height_percentage), atom_number(Height, Height_int), Height_int>0, Height_int<101}.

extract_height(height_absolute(Height_int)) --> 
    [Height], 
    {atom_number(Height, Height_int), Height_int>0}.


% extract_source(-Source)
% Extracts a valid image source with an accepted extension.
extract_source(source(Source)) --> 
    ['"'], [Source], ['"'],
    {atomic_list_concat([_, Extension], '.', Source), member(Extension, ['jpg', 'jpeg', 'png', 'gif', 'svg'])}.

% extract_aspect(-Aspect)
% Extracts aspect ratio information.
extract_aspect(width_x_hight_aspect(Width_aspect_int, Height_aspect_int)) --> 
    [Width_X_Height],
    {atomic_list_concat([Width_aspect, Height_aspect],'x', Width_X_Height)},
    {atom_number(Width_aspect, Width_aspect_int), Width_aspect_int>0},
    {atom_number(Height_aspect, Height_aspect_int), Height_aspect_int>0}.

% extract_size(-Size)
% Extracts absolute size information.
extract_size(width_x_absolute_size(Width_absolute_int, Height_absolute_int)) --> 
    [Width_X_Height],
    {atomic_list_concat([Width_absolute, Height_absolute],'x',Width_X_Height)},
    {atom_number(Width_absolute, Width_absolute_int), Width_absolute_int>0},
    {atom_number(Height_absolute,Height_absolute_int), Height_absolute_int>0}.

% extract_reference(-Reference)
% Extracts a reference string.
extract_reference(reference(Reference)) --> 
    ['"'], list_of_words(Reference_list), 
    ['"'], {atomic_list_concat(Reference_list, ' ', Reference)}.

extract_adjacency(adjacency(Adjacency, Reference)) --> 
    [Adjacency], 
    ['"'], list_of_words(Reference_list), 
    ['"'], {Adjacency = 'above', 
    atomic_list_concat(Reference_list, ' ', Reference)}.

extract_adjacency(adjacency(Adjacency, Reference)) --> 
    [Adjacency], 
    ['"'], list_of_words(Reference_list), 
    ['"'], {Adjacency = 'below', atomic_list_concat(Reference_list, ' ', Reference)}.

extract_adjacency(adjacency(Adjacency, Reference)) --> 
    [Adjacency], 
    ['"'], list_of_words(Reference_list), 
    ['"'], {Adjacency = 'leftof', atomic_list_concat(Reference_list, ' ', Reference)}.

extract_adjacency(adjacency(Adjacency, Reference)) --> 
    [Adjacency], 
    ['"'], list_of_words(Reference_list), 
    ['"'], {Adjacency = 'rightof', atomic_list_concat(Reference_list, ' ', Reference)}.

% extract_content(-Content)
% Extracts content information.
extract_content(content(Content)) --> 
    ['"'], list_of_words(ContentList), 
    ['"'], {atomic_list_concat(ContentList, ' ', Content)}.

% list_of_words(-Words)
% Parses a sequence of words.
list_of_words([]) --> 
    [].
list_of_words([Word | NextWord]) --> 
    [Word], 
    list_of_words(NextWord), 
    {Word \= '"'}.

% specifications_list(-Specifications)
% Parses a list of specifications for an asset.
% - Specifications: Output list of parsed specifications.
specifications_list([]) --> [].
specifications_list([Current_information | Next_information]) --> specification(Current_information), specifications_list(Next_information).


% The dimensions of a poster are always going to be a positive number. If by mistake there is a poster specification with say alphabet
% or a negative number as a dimension, our dcg will fail immedeiately.
specification(Dimensions) --> 
    ['\n', '\t'], [dimensions] , [:], extract_dimensions(Dimensions).

% The File_name mentioned in poster specification should always end with 'html' extension in order to ensure only an HTML poster will be 
% printed at the end of the project. If there is any other extension mentioned, our dcg will fail. 
specification(File_name) --> 
    ['\n', '\t'], [filename] , [:], extract_filename(File_name).

% The values that position property can take are only 8, namely, 
% top-edge, bottom-edge, left-edge, right-edge, top-left, top-right, bottom-left, bottom-right. If there is any other value written while
% defining the position, our dcg will fail.
specification(Position) --> 
    ['\n', '\t'], [position] , [:], extract_position(Position).

% While extracting the Width_Percentageage and heightPercentage we check it should be a positive integer and it should lie between 0 and 101,
% (both 0 and 101 exclusive).
specification(Width) --> 
    ['\n', '\t'], [width] , [:], extract_width(Width).

% While extracting the Width_Percentageage and heightPercentage we check it should be a positive integer and it should lie between 0 and 101,
% (both 0 and 101 exclusive).
specification(Height) --> 
    ['\n', '\t'], [height] , [:], extract_height(Height).

%  The source which is a relative path to an image source should always end with extensions, JPEG, JPG, GIF, PNG and SVG. We are just 
% considering these image extensions, if there is any other extension given, our dcg will fail. This is to ensure that a path to a pdf 
specification(Source) --> 
    ['\n', '\t'], [source] , [:], extract_source(Source).

%  Size and aspect should be positive integers only. 
specification(AspectRatio) --> 
    ['\n', '\t'], [aspect] , [:], extract_aspect(AspectRatio).

specification(Size) --> 
    ['\n', '\t'], [size] , [:], extract_size(Size).

specification(Reference) --> 
    ['\n', '\t'], [ref] , [:], extract_reference(Reference).

specification(Adjacency) --> 
    ['\n', '\t'], [adjacency] , [:], extract_adjacency(Adjacency).

% The values that adjacency property can take are only 4, namely, 
% above, below, leftof, rightof. If there is any other value specified our dcg will fail. 
specification(Content) --> ['\n', '\t'], [content] , [:], extract_content(Content).

/*** End Of DCG ***/


/*** Additional Predicates ***/

% get_poster_list(+Asset_list, -Poster_list)
% Retrieves the list of poster details from the parsed asset list.
% - Asset_list: Input list containing parsed assets.
% - Poster_list: Output list of details about the poster asset.


% get_poster_list(+Asset_list, -Poster_list)
get_poster_list([Poster_list | _], Poster_list).

% get_dimensions(+Poster_list, -Total_rows, -Total_columns)
% Extracts the dimensions of the poster from its specifications.
% - Poster_list: Input list containing poster details.
% - Total_rows: Output total number of rows.
% - Total_columns: Output total number of columns
get_dimensions(Poster_list,Total_rows,Total_columns) :- 
    member(row_x_column(Total_rows,Total_columns), Poster_list).

% get_filename(+Poster_list, -File_name)
% Extracts the filename of the poster from its specifications.
% - Poster_list: Input list containing poster details.
% - File_name: Output filename of the poster.
get_filename(Poster_list,File_name) :- member(filename(File_name), Poster_list).

% remove_poster_list(+Asset_list, -Asset_list_none_poster)
% Removes the poster details from the asset list, leaving other assets.
% - Asset_list: Input list containing all parsed assets.
% - Asset_list_none_poster: Output list without the poster asset.
remove_poster_list([_| Asset_list_none_poster], Asset_list_none_poster).

% box_id(+Box, -Id)
% Retrieves the ID of a box.
% - Box: Input box structure.
% - Id: Output ID of the box.
box_id(box(id = Id, type = _, content = _, row = (_, _), col = (_,_)), Id).

% box_type(+Box, -Type)
% Retrieves the type of a box.
% - Box: Input box structure.
% - Type: Output type of the box.
box_type(box(id = _, type = Type, content = _, row = (_, _), col = (_,_)), Type).

% box_row(+Box, -R0, -R1)
% Retrieves the row coordinates of a box.
% - Box: Input box structure.
% - R0: Output starting row.
% - R1: Output ending row.
box_row(box(id = _, type = _, content = _, row = (R0, R1), col = (_,_)), R0, R1).


% box_col(+Box, -C0, -C1)
% Retrieves the column coordinates of a box.
% - Box: Input box structure.
% - C0: Output starting column.
% - C1: Output ending column.
box_col(box(id = _, type = _, content = _, row = (_,_), col = (C0,C1)), C0, C1).

% box_content(+Box, -Content)
% Retrieves the content of a box.
% - Box: Input box structure.
% - Content: Output content of the box.
box_content(box(id = _, type = _, content = Content, row = (_, _), col = (_,_)), Content).

% is_header(?Type)
% Specifies that the type is a header.
is_header('header').

% is_text(?Type)
% Specifies that the type is a text.
is_text('text').

% is_image(?Type)
% Specifies that the type is an image.
is_image('image').

% boxes_generate(+Asset_list_none_poster, -Boxes)
% Generates a list of boxes for the assets (excluding the poster).
% - Asset_list_none_poster: Input list of assets without the poster.
% - Boxes: Output list of generated boxes.
boxes_generate([],[]).
boxes_generate([Asset_list | Asset_lists], [Box | Boxes]) :- 
    box(Asset_list, Box), 
    boxes_generate(Asset_lists, Boxes).

% box(+OneAsset, -Box)
% Generates a box structure from a single asset.
% - OneAsset: Input asset information.
% - Box: Output box structure.
box(Asset_list, Box) :- 
    assign_box_type(Asset_list, Box), 
    assign_box_content(Asset_list, Box).

% assign_box_type(+Asset_list, -Box)
% Assigns the type to a box based on the asset's properties.
% - Asset_list: Input asset information.
% - Box: Output box with the type assigned.

% header
assign_box_type(Asset_list, box(id = _, type = Type, content = _, row = (_, _), col = (_,_))) :- 
    member(title, Asset_list), 
    is_header(Type).
assign_box_type(Asset_list, box(id = _, type = Type, content = _, row = (_, _), col = (_,_))) :- 
    member(section, Asset_list), 
    is_header(Type).
% text
assign_box_type(Asset_list, box(id = _, type = Type, content = _, row = (_, _), col = (_,_))) :- 
    member(caption, Asset_list), 
    is_text(Type).
assign_box_type(Asset_list, box(id = _, type = Type, content = _, row = (_, _), col = (_,_))) :- 
    member(text, Asset_list), 
    is_text(Type).

% image
assign_box_type(Asset_list, box(id = _, type = Type, content = _, row = (_, _), col = (_,_))) :- 
    member(image, Asset_list), 
    is_image(Type).
assign_box_type(Asset_list, box(id = _, type = Type, content = _, row = (_, _), col = (_,_))) :- 
    member(figure, Asset_list), 
    is_image(Type).

% assign_box_content(+Asset_list, -Box)
% Assigns the content to a box based on the asset's properties.
% - Asset_list: Input asset information.
% - Box: Output box with the content assigned.
assign_box_content(Asset_list, box(id = _, type = _, content = Content, row = (_, _), col = (_,_))) :- 
    member(content(Content), Asset_list).
assign_box_content(Asset_list, box(id = _, type = _, content = Source, row = (_,_), col = (_,_))) :- 
    member(source(Source), Asset_list).

% assign_box_id(?Boxes)
% Assigns unique IDs to each box in the list.
% - Boxes: List of boxes with IDs assigned.
assign_box_id(Boxes) :- asset_id(Boxes, 1).

% asset_id(+Boxes, +StartingId)
% Recursive helper predicate to assign IDs to boxes.
% - Boxes: List of boxes to assign IDs to.
% - StartingId: Current ID to assign.
asset_id([], _).
asset_id([Box | Boxes], Id) :- box_id(Box, Id), NewId is Id +1, asset_id(Boxes, NewId).


% generates_adjacency(+Boxes, +Asset_list_none_poster, -Reference_box_adjacency)
% Generates reference-box pairs for adjacency handling.
% - Boxes: List of boxes.
% - Asset_list_none_poster: List of assets without the poster.
% - Reference_box_adjacency: Output list of reference-box pairs.
generates_adjacency([], [], []).
generates_adjacency([Box|Boxes], [Asset_list|Asset_lists], [Reference - Box|References]) :-
    member(reference(Reference), Asset_list), 
    generates_adjacency(Boxes, Asset_lists, References). 

generates_adjacency([_|Boxes], [Asset_list|Asset_lists], [References]) :-
    \+member(reference(_), Asset_list), 
    generates_adjacency(Boxes, Asset_lists, References).


% flatten_adjacency_list(+Reference_box_list, -Flattened_reference_box_list)
% Flattens a list of reference-box pairs.
% - Reference_box_list: Input list of reference-box pairs.
% - Flattened_reference_box_list: Output flattened list.
flatten_adjacency_list(Reference_box_list, Flattened_reference_box_list) :- 
    flatten(Reference_box_list, Flattened_reference_box_list).                                               


% constrain_boxes(+Boxes, -ConstrainedAssetLists, +Total_rows, +Total_columns, +Flattened_reference_box_list)
% Applies constraints to all boxes based on their properties.
% - Boxes: Input list of boxes.
% - ConstrainedAssetLists: Output list of constrained asset lists.
% - Total_rows: Total number of rows in the layout.
% - Total_columns: Total number of columns in the layout.
% - Flattened_reference_box_list: Flattened list of reference-box pairs.
constrain_boxes([], [], _ , _, _).
constrain_boxes([Box | Boxes], [ConstrainedAssetList | ConstrainedAssetLists], Total_rows, Total_columns, Flattened_reference_box_list) :- 
    constrain_box(Box, ConstrainedAssetList, Total_rows, Total_columns, Flattened_reference_box_list),
    constrain_boxes(Boxes, ConstrainedAssetLists, Total_rows, Total_columns, Flattened_reference_box_list).

% constrain_box(+Box, -ConstrainedAssets, +Total_rows, +Total_columns, +Flattened_reference_box_list)
% Applies constraints to a single box based on its properties.
% - Box: Input box structure.
% - ConstrainedAssets: Output constrained assets.
% - Total_rows: Total number of rows in the layout.
% - Total_columns: Total number of columns in the layout.
% - Flattened_reference_box_list: Flattened list of reference-box pairs.
constrain_box(_, [], _, _, _).
constrain_box(Box, [ConstrainedAsset|ConstrainedAssets],  Total_rows, Total_columns, Flattened_reference_box_list) :- 
    call(ConstrainedAsset, Box, Total_rows, Total_columns, Flattened_reference_box_list), 
    constrain_box(Box, ConstrainedAssets, Total_rows, Total_columns, Flattened_reference_box_list).



% general_row_column_constraints(+Boxes, +Total_rows, +Total_columns)
% Applies global row and column constraints to all boxes.
% - Boxes: Input list of boxes.
% - Total_rows: Total number of rows in the layout.
% - Total_columns: Total number of columns in the layout.
general_row_column_constraints([], _, _).
general_row_column_constraints([Box | Boxes], Total_rows, Total_columns) :- 
    box_row(Box, R0, R1), box_col(Box, C0, C1), 
    Row_label is Total_rows + 1,
    Column_label is Total_columns+1,
    R0 in 1..Row_label, R1 in 1..Row_label,
    C0 in 1..Column_label, C1 in 1..Column_label,
    R1 #> R0, C1 #> C0,
    general_row_column_constraints(Boxes, Total_rows, Total_columns).

% Base case: No boxes remain, no overlapping possible.
overlapping_rows([]).
overlapping_rows([_]).

 % Base case: A single box remains, no overlapping possible.
overlapping_rows([Box1, Box2 | Boxes]) :- 
    % Ensure the ending row of Box1 is the starting row of Box2 to prevent overlap.
    box_row(Box1, _, R1), 
    box_row(Box2, R2, _), 
    R2 #= R1, 
    overlapping_rows([Box2 | Boxes]).
overlapping_rows([_, Box2 | Boxes]) :- 
    % Ensure the first row of Box2 is the top-most row (row 1) if it's the first box.
    box_row(Box2, R2, _), 
    R2 #= 1, 
    overlapping_rows([Box2 | Boxes]).


% Base case: No boxes remain, no overlapping possible.
overlapping_col([]).
overlapping_col([_]).
% Base case: A single box remains, no overlapping possible.
overlapping_col([Box1, Box2 | Boxes]) :- 
    % Ensure the ending column of Box1 is the starting column of Box2 to prevent overlap.
    box_col(Box1, _, C1), 
    box_col(Box2, C2, _), 
    C2 #= C1,
    overlapping_col([Box2 | Boxes]).
overlapping_col([_, Box2 | Boxes]) :- 
    box_col(Box2, C2, _), 
    % Ensure the first column of Box2 is the left-most column (column 1) if it's the first box.
    C2 #= 1,
    overlapping_col([Box2 | Boxes]).

% Placeholder predicates for asset types. These do not impose constraints for certain asset types.
title(_, _, _, _).
text(_, _, _, _).
figure(_, _, _, _).
image(_, _, _, _).
caption(_, _, _, _).
section(_, _, _, _).
content(_, _, _, _, _).
source(_, _, _, _, _).
reference(_, _, _, _, _).

% Applies position-based constraints to boxes.
position('top-edge', Box, _, _, _) :- 
    box_row(Box, R0, _), 
    R0 #= 1. % Ensures the box starts at the top row.

position('bottom-edge', Box, Total_rows, _, _) :- 
    box_row(Box, _, R1), 
    R1 #= (Total_rows+1). % Places the box at the bottom row.

position('left-edge', Box, _, _, _) :- 
    box_col(Box,C0,_), 
    C0 #= 1. % Aligns the box to the leftmost column.

position('right-edge', Box, _, Total_columns, _) :- 
    box_col(Box,_,C1), 
    C1 #= (Total_columns+1). % Aligns the box to the rightmost column.

position('top-left', Box, _, _, _) :- 
    box_row(Box, R0, _), 
    box_col(Box, C0, _), 
    R0 #= 1, C0 #=1. % Places the box at the top-left corner.

position('top-right', Box, _, Total_columns, _) :- 
    box_row(Box, R0, _), 
    box_col(Box, _, C1), 
    R0 #= 1, 
    C1 #= (Total_columns+1). % Places the box at the top-right corner.

position('bottom-left', Box, Total_rows, _, _) :- 
    box_row(Box, _, R1), 
    box_col(Box, C0, _),
    R1 #= (Total_rows+1), 
    C0 #=1. % Places the box at the bottom-left corner.

position('bottom-right', Box, Total_rows, Total_columns, _) :- 
    box_row(Box, _, R1), 
    box_col(Box, _, C1), 
    R1 #= (Total_rows+1), 
    C1 #= (Total_columns+1). % Places the box at the bottom-right corner.

% Constrains the width of a box as a percentage of the total columns.
width_percentage(Width_int, Box, _, Total_columns, _) :- 
    box_col(Box, C0, C1), 
    WidthFloat is ((Width_int/100) * Total_columns), 
    ceiling(WidthFloat, Width), 
    Width #= (C1 - C0).

% Constrains the absolute width of a box.
widthAbsolute(Width_int, Box, _, _, _) :- 
    box_col(Box, C0, C1), 
    Width_int #= (C1 - C0).

% Constrains the height of a box as a percentage of the total rows.
height_percentage(Height_int, Box, Total_rows, _, _) :- 
    box_row(Box, R0, R1), 
    HeightFloat is ((Height_int/100) * Total_rows), 
    ceiling(HeightFloat, Height), 
    Height #= (R1 - R0).

% Constrains the absolute height of a box.
height_absolute(Height_int, Box, _, _, _) :- 
    box_row(Box, R0, R1), 
    Height_int #= (R1 - R0).

% Defines aspect ratio constraints for a box.
width_x_hight_aspect(Width_aspect_int, _, Box, _, _, _) :- 
    box_row(Box, R0, R1), 
    box_col(Box, C0, C1),
    (C1 - C0) #= (Width_aspect_int * (R1 - R0)).

% Constrains a box to have specific absolute dimensions.
width_x_absolute_size(Width_absolute_int, Height_absolute_int, Box, _, _, _) :- 
    box_row(Box, R0, R1), 
    box_col(Box, C0, C1),
    Width_absolute_int #= (C1 - C0), 
    Height_absolute_int #= (R1 - R0).

% Adjacency constraints for boxes based on references.
% Places the box above the referenced box.
adjacency(above, Ref, Box, _, _, Flattened_reference_box_list) :- 
    member(Ref-Box2,Flattened_reference_box_list), 
    box_row(Box2, R0, _), 
    box_row(Box, _, R3),
    R0 #= R3.

% Places the box below the referenced box.
adjacency(below, Ref, Box, _, _, Flattened_reference_box_list) :- 
    member(Ref-Box2,Flattened_reference_box_list), 
    box_row(Box2, _, R1), 
    box_row(Box, R2, _),
    R1 #= R2.

% Places the box to the left of the referenced box.
adjacency(leftof, Ref, Box, _, _ ,Flattened_reference_box_list) :- 
    member(Ref-Box2,Flattened_reference_box_list), 
    box_col(Box2, C0, _), 
    box_col(Box, _, C3), 
     C0 #= C3.

% Places the box to the right of the referenced box.                                                                    
adjacency(rightof, Ref, Box, _, _ ,Flattened_reference_box_list) :- 
    member(Ref-Box2,Flattened_reference_box_list), 
    box_col(Box2, _, C1),
    box_col(Box, C2, _), 
    C1 #= C2.

% Labels the row and column variables for each box.
% Base case: No boxes to label.
labelling_box([]).
labelling_box([Box | Boxes]) :- 
    % Labels the current box.
    label_box(Box), 
     % Recursively labels the remaining boxes.
    labelling_box(Boxes).

% Applies labeling heuristics based on box type.
label_box(Box) :- 
    box_type(Box, header), 
    box_row(Box, R0, R1), 
    box_col(Box, C0, C1), 
    labeling([min(C1-C0), min(R1-R0)],[C0,C1,R0, R1]).

label_box(Box) :- 
    box_type(Box, text), 
    box_row(Box, R0, R1), 
    box_col(Box, C0, C1), 
    labeling([min(C1-C0), min(R1-R0)],[C0,C1,R0, R1]).

label_box(Box) :- 
    box_type(Box, image), 
    box_row(Box, R0, R1), 
    box_col(Box, C0, C1), 
    labeling([max(C1-C0), max(R1-R0)],[C0,C1,R0, R1]).


% Passes labeled boxes for output generation.
layout_boxes(Boxes,Boxes).

run :-

  % Reads the poster specification.  
  input('spec.poster', Atoms),

  % Parses the constraints.
  atoms_list(Asset_list, Atoms, []), 
  
  % Extracts the poster's metadata.
  get_poster_list(Asset_list,Poster_list),

  % Retrieves grid dimensions.
  get_dimensions(Poster_list,Total_rows, Total_columns), 

  % Retrieves the output filename.                 
  get_filename(Poster_list,File_name),

  % Removes metadata from the asset list.
  remove_poster_list(Asset_list,Asset_list_none_poster), 

  % Generates box structures for assets.   
  boxes_generate(Asset_list_none_poster,Boxes), 

  % Assigns unique IDs to the boxes.                  
  assign_box_id(Boxes),  

  % Generates adjacency relationships.                
  generates_adjacency(Boxes,Asset_list_none_poster,Reference_box_list),

  % Flattens adjacency pairs. 
  flatten_adjacency_list(Reference_box_list, Flattened_reference_box_list), 

  % Applies global constraints.
  general_row_column_constraints(Boxes, Total_rows, Total_columns),

  % Checks and resolves row overlaps.
  overlapping_rows(Boxes),

   % Checks and resolves column overlaps. 
  overlapping_col(Boxes),

  % Applies constraints.
  constrain_boxes(Boxes, Asset_list_none_poster, Total_rows, Total_columns, Flattened_reference_box_list), 

  % Labels all boxes.
  labelling_box(Boxes),
  
  % Generates the HTML output.
  output(Boxes,File_name,Total_columns,Total_rows).