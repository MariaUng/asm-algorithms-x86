# Data Processing and Assembly Algorithms 

This project implements several algorithms in **x86 assembly**, focusing on low-level memory manipulation, recursion, string processing, and data structure construction.

## Linked List Construction

The `sort` function receives an array of nodes and links them into a **sorted singly linked list** based on their values.
Nodes are connected in ascending order by updating their `next` pointers without modifying their physical order in memory. The function returns the head of the constructed list or `NULL` if a valid starting node is not found.

## Word Extraction and Sorting

The `get_words` function splits a text string into words using delimiters (`" ,.\n"`), dynamically allocates memory for each word, and stores pointers in an output array.
The `sort` function then orders the words using `qsort`, sorting primarily by **length** and secondarily **lexicographically**. The comparison logic is implemented in the `compare` function using `strlen` and `strcmp`.

## KFib Recursive Sequence

The `kfib` function computes the **KFib(n)** term recursively, defined as the sum of the previous **K terms**.
Base cases handle `n < K` and `n == K`, while the general case recursively evaluates `KFib(n - i)` for `i = 1..K`, accumulating the results on the stack.

## Palindrome Processing

The `check_palindrome` function determines whether a string is a palindrome by comparing characters symmetrically from both ends toward the center.
The `composite_palindrome` function generates the **longest possible palindrome** by concatenating subsets of input strings. Each candidate combination is tested, and the best palindrome (by length and lexicographic order) is returned.

The implementation demonstrates effective use of **stack management, recursion, dynamic memory allocation, and bitwise operations** in assembly language.
