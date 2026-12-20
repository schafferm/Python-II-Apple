import machine as z
import io,contextlib
def view():
 b=io.StringIO()
 with contextlib.redirect_stdout(b): z.display()
 return b.getvalue()
z.go('new\rdef function(x):\r    return x+1\r\rfunction(4)\r')
assert view().endswith('5\n>>>\n'),view()
z.go('function(12)\r')
assert view().endswith('13\n>>>\n'),view()
print('PASS interactive definition and repeated calls')
z.go('new\rdir(str)\rdir(list)\r')
assert 'SPLIT(' in view() and 'APPEND(' in view()
print('PASS method discovery')
