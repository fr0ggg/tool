-- AXOLOTL (stella C): l'axolotl fa un sorriso enorme "^_^" e le sue branchie rosa (tre piumette per
-- lato) si gonfiano e brillano: un cuoricino di scintille rigenera lui e chi l'ha creato. Poi gonfia
-- le guance e soffia tre bolle rosa che galleggiano ondeggiando verso il nemico (cerchio rosa dove
-- arriveranno). Chi viene preso resta chiuso dentro una BOLLA-CULLA che lo solleva e lo fa dondolare,
-- stordito, finche' fa "POP!". Alla fine l'axolotl saluta: "BLUB BLUB!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROSA = Color3.fromRGB(255, 150, 200)
	local FUCSIA = Color3.fromRGB(235, 60, 160)

	local function bubbles(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ROSA)
		S.hold(me, 2.6)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local h = S.height(model)

		-- 1) sorriso e branchie che si gonfiano (seguono il modello)
		S.say(model, "^_^", FUCSIA, 0.9)
		local gills = {}
		for side = -1, 1, 2 do
			for i = 1, 3 do
				local g = S.lid(model, { size = Vector3.new(0.12, 0.12, 0.12), pos = Vector3.new(side * h * (0.45 + i * 0.12), h * (0.55 + i * 0.12), -h * 0.6), color = FUCSIA })
				g.part.Material = Enum.Material.Neon
				gills[#gills + 1] = g
			end
		end
		S.anim(2.4, function(a)
			local s = 0.12 + (0.35 + math.sin(a * 18) * 0.12) * h * 0.4 * math.sin(math.min(1, a * 1.3) * math.pi)
			for i = 1, #gills do
				if gills[i].part.Parent then
					gills[i].part.Size = Vector3.new(s * 0.6, s * 1.6, s * 0.6)
				end
			end
		end, function()
			for i = 1, #gills do
				if gills[i].part.Parent then
					gills[i].part:Destroy()
				end
			end
		end)

		-- rigenera se' e il creatore
		local owner = S.owner(rec)
		G.heal(me, 15)
		S.show("sparkle", me, { c = ROSA, n = 10 })
		if owner and owner.alive and (G.pos(owner) - me.pos).Magnitude < 30 then
			G.heal(owner, 6 * k, me)
			S.show("glyphs", owner, { tx = "+", c = ROSA, mode = "rise", n = 8, dur = 1.2 })
		end

		-- 2) tre bolle verso il nemico
		local caught = false
		for i = 1, 3 do
			G.after(0.5 + (i - 1) * 0.3, function()
				if not (me.alive and S.alive(rec) and t.alive and model.Parent) then
					return
				end
				local from = me.pos + me.facing * (h * 0.8) + UP * (h * 0.5)
				local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
				local to = S.ground(G.pos(t) + side * (i - 2) * 1.5) + UP * 1.5
				local time = math.clamp((to - from).Magnitude / 16, 0.7, 1.4)
				S.warn(to - UP * 1.5, 2.2, time, c)
				local b = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), pos = from, color = c, transp = 0.45, life = time + 0.3 })
				local sideW = math.random() * 6
				S.anim(time, function(a)
					if b.Parent then
						b.Position = from:Lerp(to, a) + side * math.sin(a * 9 + sideW) * 0.7 + UP * math.sin(a * math.pi) * 2
					end
				end, function()
					if b.Parent then
						b:Destroy()
					end
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("pop", { c = c, pos = to, r = 2 })
					local n, list = S.hit(me, to, 2.2, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					if n > 0 and not caught then
						caught = true
						local o = list[1].u
						S.status(o, "stun", 1.1, 1, me)
						-- la bolla-culla: lo avvolge, lo solleva e lo fa dondolare
						local big = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), pos = G.pos(o), color = ROSA, transp = 0.65, life = 1.4 })
						G.knock(o, UP * 22)
						S.anim(1.1, function(a)
							if big.Parent and o.alive then
								big.Position = G.pos(o) + Vector3.new(math.sin(a * 12) * 0.5, 0, 0)
							end
						end, function()
							if big.Parent then
								big:Destroy()
							end
							S.show("label", G.pos(o) + UP * 4, { tx = "POP!", c = FUCSIA })
						end)
					end
				end)
			end, "bolla")
		end

		-- 3) saluto finale
		G.after(2.4, function()
			if me.alive and model.Parent then
				S.say(model, "BLUB BLUB!", ROSA, 1)
			end
		end, "axolotl saluta")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return bubbles(me, t, rec)
				end,
			}
		end,
	}
end
