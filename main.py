import re

EMPTY, EPS = '∅', 'ε'

def union(a, b):
    if a == EMPTY: return b
    if b == EMPTY: return a
    if a == b: return a
    return f'({a}|{b})'

def concat(a, b):
    if EMPTY in (a, b): return EMPTY
    if a == EPS: return b
    if b == EPS: return a
    return f'({a}{b})'

def star(a):
    if a in (EMPTY, EPS): return EPS
    return f'({a})*'

# --- основной алгоритм ---
def state_elimination(dfa):
    S = list(dfa['states']) + ['#S', '#F']
    R = {(i, j): EMPTY for i in S for j in S}

    # прямые переходы
    for (q, a), p in dfa['delta'].items():
        R[(q, p)] = union(R[(q, p)], a)

    # ε-переходы от новых состояний
    R[('#S', dfa['start'])] = union(R[('#S', dfa['start'])], EPS)
    for f in dfa['accepting']:
        R[(f, '#F')] = union(R[(f, '#F')], EPS)

    # исключаем исходные состояния
    for k in list(dfa['states']):
        for i in S:
            if i == k: continue
            for j in S:
                if j == k: continue
                R[(i, j)] = union(
                    R[(i, j)],
                    concat(concat(R[(i, k)], star(R[(k, k)])), R[(k, j)])
                )
        S.remove(k)

    return R[('#S', '#F')]

# --- проверка регулярки на словах ---
def regex_to_python(regex):
    # ∅ -> (?!x)x  (ничего не матчит), ε -> ''
    return regex.replace('∅', '(?!x)x').replace('ε', '')

def test_words(dfa, regex, words):
    py_re = regex_to_python(regex)
    def by_dfa(w):
        q = dfa['start']
        for c in w:
            q = dfa['delta'].get((q, c))
            if q is None: return False
        return q in dfa['accepting']
    for w in words:
        a = by_dfa(w)
        b = bool(re.fullmatch(py_re, w))
        print(f'{w!r:10} DFA={a!s:5} RE={b!s:5} ok={a==b}')

# --- демонстрация ---
dfa = {
    'states': {'q0', 'q1'},
    'alphabet': {'a', 'b'},
    'delta': {
        ('q0','a'): 'q1', 
        ('q0','b'): 'q0',
        ('q1','a'): 'q1', 
        ('q1','b'): 'q0'
    },
    'start': 'q0',
    'accepting': {'q1'},
}

regex = state_elimination(dfa)
print('Итоговое выражение:', regex)
test_words(dfa, regex, ['', 'a', 'b', 'ab', 'ba', 'aa', 'abb', 'bba', 'bababb', 'aaaaaaaab', 'bbbbbbbbaaaba'])