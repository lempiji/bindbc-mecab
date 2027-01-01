// Compile only, once with each BindMeCab version. No MeCab library required.
// dmd -o- -Isource -I<loader-source> -version=BindMeCab_Static tests/signatures.d
// dmd -o- -Isource -I<loader-source> -version=BindMeCab_Dynamic tests/signatures.d
module signatures;

import bindbc.mecab;
import std.meta : AliasSeq;

template matches(alias symbol, Expected)
{
    version (BindMeCab_Static)
        enum matches = is(typeof(&symbol) == Expected);
    else
        enum matches = is(typeof(symbol) == Expected);
}

extern(C) nothrow @nogc
{
    alias Model = mecab_model_t* function(const(char)*);
    alias Sparse = const(char)* function(mecab_t*, const(char)*);
    alias Sized = const(char)* function(mecab_t*, const(char)*, size_t);
    alias Buffer = char* function(mecab_t*, const(char)*, size_t, char*, size_t);
    alias NBest = char* function(mecab_t*, size_t, const(char)*, size_t, char*, size_t);
    alias Sentence = const(char)* function(mecab_lattice_t*);
}

static assert(matches!(mecab_model_new2, Model));
static assert(matches!(mecab_sparse_tostr, Sparse));
static assert(matches!(mecab_sparse_tostr2, Sized));
static assert(matches!(mecab_sparse_tostr3, Buffer));
static assert(matches!(mecab_nbest_sparse_tostr3, NBest));
static assert(matches!(mecab_lattice_get_sentence, Sentence));

private void calls(mecab_t* tagger, mecab_lattice_t* lattice,
                   const(char)* text, char* writable, char* buffer) nothrow @nogc
{
    static foreach (input; AliasSeq!(text, writable))
    {
        mecab_model_new2(input);
        mecab_sparse_tostr(tagger, input);
        mecab_sparse_tostr2(tagger, input, 1);
        mecab_sparse_tostr3(tagger, input, 1, buffer, 8)[0] = 0;
        mecab_nbest_sparse_tostr3(tagger, 1, input, 1, buffer, 8)[0] = 0;
    }
    static assert(!__traits(compiles, mecab_lattice_get_sentence(lattice)[0] = 0));
}
