"""Run the two thesis scripts in a temporary directory on a fixed test case."""
import csv
from pathlib import Path
import subprocess
import sys
import tempfile
from Bio import SeqIO

here = Path(__file__).resolve().parent
root = here.parent
data = (here / 'input.fa').read_bytes()
with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    for name in ['FASTA_file.fa', 'FASTA_file.aln_mafft.fa']:
        (work / name).write_bytes(data)
    for script in ['n_percentage.py', 'filter_aligned_n.py']:
        code = (root / script).read_text(encoding='utf8')
        if '/path/to/the/files/' not in code:
            raise RuntimeError(f'Check path settings in {script} before running this demo.')
        (work / script).write_text(code.replace('/path/to/the/files/', './'), encoding='utf8')
        subprocess.run([sys.executable, script], cwd=work, check=True)
    table = work / 'n_percentage.csv'
    with table.open(newline='') as f:
        rows = list(csv.reader(f))[1:]
    filtered = work / 'FASTA_file_Nless.aln_mafft.fa'
    records = [(r.id, str(r.seq)) for r in SeqIO.parse(filtered, 'fasta')]
    ids = ['H01','H02','H03','M01','M02','M03']
    expected = ['ACTACGACG']*3 + ['ACTTCGACG']*2 + ['ACTTCGGCG']
    if records != list(zip(ids, expected)):
        raise ValueError('Unexpected IDs or filtered bases')
    if [(i,float(p)) for i,p in rows] != list(zip(ids,[0,8.33,16.67,0,0,0])):
        raise ValueError('Unexpected missingness')
    (here/'filtered.fa').write_bytes(filtered.read_bytes())
    (here/'n_percentage.csv').write_bytes(table.read_bytes())
print('PASS | 6 records | 12 to 9 sites | 3 distinct retained sequences')

# Draw the test alignment directly from the input and verified results.
source = [str(r.seq) for r in SeqIO.parse(here/'input.fa', 'fasta')]
drop = [j for j,c in enumerate(zip(*source)) if 'N' in ''.join(c).upper()]
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="960" height="420" viewBox="0 0 960 420">',
       '<rect width="100%" height="100%" fill="#f7fafb"/>']
def label(x,y,s,size=16,color='#173449',bold=400):
    svg.append(f'<text x="{x}" y="{y}" font-family="Arial,sans-serif" font-size="{size}" fill="{color}" font-weight="{bold}">{s}</text>')
label(32,40,'Which sites survive the missing-data filter?',26,bold=700)
label(32,70,'Synthetic alignment   /   Orange columns contain N or n in at least one sample and are removed.')
label(32,112,'ID',15,bold=700)
for j in range(12):
    label(114+40*j,112,str(j+1),14)
label(608,112,'N (%)',15,bold=700)
label(714,112,'Retained sequence',15,bold=700)
for i,seq in enumerate(source):
    y = 145+i*37
    label(32,y,ids[i],17,bold=700)
    for j,c in enumerate(seq):
        bg = '#ffdbbf' if j in drop else '#ccece6'
        svg.append(f'<rect x="{103+40*j}" y="{y-23}" width="37" height="32" fill="{bg}" rx="4"/>')
        missing = c.upper()=='N'
        label(115+40*j,y,c,18,'#ae3211' if missing else '#173449',700 if missing else 400)
    label(608,y,format(float(rows[i][1]),'.2f'),17)
    for k,c in enumerate(records[i][1]):
        label(714+k*21,y,c,18,'#046c65' if c!=records[0][1][k] else '#173449',700 if c!=records[0][1][k] else 400)
label(32,389,'12 input sites    /    9 retained sites    /    3 distinct sequences after filtering',18,bold=700)
(here/'alignment.svg').write_text('\n'.join(svg+['</svg>']),encoding='utf8')
