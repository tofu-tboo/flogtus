extends GeneratorTask

func exe(ctx: FloatingGenerator2, highest: Floating) -> void:
	var tracker: FloatingTracker = FloatingTracker.new()
	highest.add_child(tracker)
	tracker.target = highest
	tracker.regen.connect(ctx.generate)
