import sys
p = sys.argv[1]
s = open(p).read()

old = """        for (node, major, minor, perm) in devices:
            if not os.path.exists(self._instroot + "/dev/" + node):
                os.mknod(self._instroot + "/dev/" + node,
                         perm | stat.S_IFCHR,
                         os.makedev(major,minor))
"""
new = """        for (node, major, minor, perm) in devices:
            if not os.path.exists(self._instroot + "/dev/" + node):
                try:
                    os.mknod(self._instroot + "/dev/" + node,
                             perm | stat.S_IFCHR,
                             os.makedev(major,minor))
                except PermissionError:
                    # Local change (rootless podman SDK): no mknod in a user
                    # namespace. Bind the container's own node onto an empty
                    # file instead; unmount() undoes the bind and removes it.
                    open(self._instroot + "/dev/" + node, "w").close()
                    bm = fs.BindChrootMount("/dev/" + node, self._instroot,
                                            "/dev/" + node)
                    bm.mount()
                    self.__bindmounts.append(bm)
                    self.__dev_placeholders.append(self._instroot + "/dev/" + node)
"""
assert old in s
s = s.replace(old, new)

old2 = """        self._undo_bindmounts()
"""
new2 = """        self._undo_bindmounts()
        for node in getattr(self, "_BaseImageCreator__dev_placeholders", []):
            try:
                os.unlink(node)
            except OSError:
                pass
"""
assert s.count(old2) == 1
s = s.replace(old2, new2)

old3 = """    def __create_minimal_dev(self):
"""
new3 = """    def __create_minimal_dev(self):
        if not hasattr(self, "_BaseImageCreator__dev_placeholders"):
            self.__dev_placeholders = []
"""
assert s.count(old3) == 1
s = s.replace(old3, new3)
open(p, "w").write(s)
print("patched")
