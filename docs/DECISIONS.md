# Decision log

- D001. The remote was empty on initial clone. Start on main with engine-independent planning documents. Keep generated exports outside source control.
- D002. UE5 setup exceeds available disk and no GPU device is exposed. Propose the preinstalled stable Godot 4.7.2 with C++ via GDExtension and Windows export. Await owner approval before adopting it. Engine-specific systems will need equivalent implementations.
- D003. Keep the strict safe margin and sub-100 ms response as design goals. Report exact measurements alongside Appendix F thresholds. Separate software-rendered smoke tests from hardware performance acceptance.
