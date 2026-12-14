[![NuGet version (BioFormatsNET6)](https://img.shields.io/nuget/v/BioFormats.NET6.svg)](https://www.nuget.org/packages/BioFormats.NET6/7.1.0)
[![NuGet version (BioFormatsNET6)](https://img.shields.io/nuget/dt/BioFormats.NET6?color=g)](https://www.nuget.org/packages/BioFormats.NET6/7.1.0)

Bio-Formats 9.0.0 https://www.openmicroscopy.org/bio-formats/

Read the library version from C#:

```csharp
string version = loci.formats.FormatTools.VERSION;
```

This checkout uses the local `IKVM11` package `8.15.6-local.1`. Build it before
restoring BioFormats on a new checkout:

```powershell
dotnet pack IKVM11.net6.csproj -c Release -o artifacts/packages
dotnet build BioFormats.NET6.csproj -c Release
```

The packaging project expects an existing sibling `ikvm` build, including the
Java and CoreLib assemblies. It rebuilds `IKVM.Runtime` for net472, net6.0, and
net8.0 before packaging so both reference and runtime assemblies include the
attributes required by the Java 11 compiler. The local package feed is added
automatically when `artifacts/packages` exists; this package has not been published.

The compiler and runtime must come from matching source builds. Older runtime
assemblies lack `JavaNestAttribute` and the three-argument `InnerClassAttribute`
constructor, causing importer crashes while compiling Java metadata.
