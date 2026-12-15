// Writes decompiled C for matching functions to a file.
// Script args: <output-file> [name-filter] [limit]

import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;

import java.io.FileWriter;
import java.io.PrintWriter;

public class Decompile extends GhidraScript {
	@Override
	public void run() throws Exception {
		String[] args = getScriptArgs();
		String output = args.length > 0 ? args[0] : "/tmp/opencode/decompiled.c";
		String filter = args.length > 1 ? args[1] : "";
		int limit = args.length > 2 ? Integer.parseInt(args[2]) : 0;

		DecompInterface decompiler = new DecompInterface();
		decompiler.openProgram(currentProgram);

		int count = 0;
		try (PrintWriter out = new PrintWriter(new FileWriter(output))) {
			for (Function function : currentProgram.getFunctionManager().getFunctions(true)) {
				if (!filter.isEmpty() && !function.getName().contains(filter)) {
					continue;
				}
				if (limit > 0 && count >= limit) {
					break;
				}
				DecompileResults result = decompiler.decompileFunction(function, 60, monitor);
				out.println("// " + function.getName() + " @ " + function.getEntryPoint());
				if (result.decompileCompleted()) {
					out.println(result.getDecompiledFunction().getC());
				} else {
					out.println("// decompile failed: " + result.getErrorMessage());
				}
				count++;
			}
		} finally {
			decompiler.dispose();
		}
		println("wrote " + count + " functions to " + output);
	}
}
