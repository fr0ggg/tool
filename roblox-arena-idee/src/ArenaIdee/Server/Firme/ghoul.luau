-- GHOUL (stella I, summon): le due bestie dei sepolcri balzano come sempre, ma ogni tanto si fermano e
-- alzano una lanterna verde: il fascio di luce spazza il prato a destra e a sinistra, "DOVE SEI...?".
-- Quando la luce ti trova si blocca su di te e a terra compare la striscia verde: "TROVATO!". Il ghoul
-- salta lungo il fascio, ti atterra addosso e risucchia un po' di vita in fiammelle verdi: "SLURP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 255, 110)
	local IRON = Color3.fromRGB(50, 50, 55)

	local function hunt(me, t, rec)
		if me.lanterna or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.lanterna = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GREEN)
		local h = math.clamp(me.height or 5, 3, 9)
		S.hold(me, 2)
		local lamp = S.part({ size = Vector3.new(0.8, 1, 0.8), color = IRON, mat = "Metal", life = 2.2 })
		local flame = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 2.2 })
		local beam = S.part({ size = Vector3.new(1.4, 0.15, 12), color = c, neon = true, transp = 0.65, life = 2.2 })
		local st = { lock = nil, t = 0 }
		S.pose(me.model, "ArmR", CFrame.Angles(-2.2, 0, 0), 0.2)
		S.say(me.model, "DOVE SEI...?", c, 0.8)
		S.loop(function(dt)
			if not (me.alive and lamp.Parent) then
				return false
			end
			st.t = st.t + dt
			local base = G.flatDir(me.pos, st.lock or G.pos(t))
			if base.Magnitude < 0.1 then
				base = Vector3.new(0, 0, -1)
			end
			local d = base
			if not st.lock then
				local a = math.sin(st.t * 9) * 0.9 * (1 - st.t / 0.7)
				d = Vector3.new(base.X * math.cos(a) - base.Z * math.sin(a), 0, base.X * math.sin(a) + base.Z * math.cos(a))
			end
			me.facing = base
			local L = st.lock and math.max(2, (st.lock - me.pos).Magnitude) or 12
			local hand = me.pos + d * 1.4 + UP * h * 0.7
			lamp.CFrame = CFrame.new(hand)
			flame.CFrame = CFrame.new(hand)
			local g = S.ground(me.pos) + UP * 0.15
			beam.Size = Vector3.new(1.4, 0.15, L)
			beam.CFrame = CFrame.lookAt(g + d * L / 2, g + d * L)
			return true
		end, 2.1)
		-- la luce si blocca sul bersaglio
		G.after(0.7, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			st.lock = S.ground(G.pos(t))
			beam.Transparency = 0.35
			S.say(me.model, "TROVATO!", c, 0.7)
			S.warn(st.lock, 3.5, 0.65, c)
		end, "ghoul")
		-- il salto lungo il fascio
		G.after(1.35, function()
			local P = st.lock
			if not (me.alive and P and S.alive(rec)) then
				return
			end
			local from = me.pos
			local d = G.flatDir(from, P)
			local h0 = me.hover or 0
			S.pose(me.model, "ArmL", CFrame.Angles(-2.4, 0, 0), 0.15)
			S.anim(0.3, function(a)
				if me.alive then
					me.pos = from:Lerp(P - d * 1.2, a)
					me.hover = h0 + 5 * 4 * a * (1 - a)
				end
			end, function()
				if not me.alive then
					return
				end
				me.hover = h0
				S.pose(me.model, "ArmL", CFrame.new(), 0.2)
				S.pose(me.model, "ArmR", CFrame.new(), 0.2)
				S.show("label", P + UP * 5, { tx = "SLURP!", c = c, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				local n = S.hit(me, P, 3.5, 8 * k, { knock = 14, fx = item.fx, bag = rec })
				if n > 0 then
					for i = 1, 3 do
						local w = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 1, cf = CFrame.new(P + UP * 2) })
						S.fly(w, P + UP * 2 + Vector3.new(i - 2, 0, 0), me.pos + UP * h * 0.6, 0.4 + i * 0.1, 2, function()
							S.remove(w)
						end)
					end
					G.heal(me, 6, me)
					S.say(me.model, "MMM... PAURA FRESCA!", c, 0.9)
				end
				S.fade(beam, 0.3)
				S.fade(lamp, 0.4)
				S.fade(flame, 0.4)
			end)
		end, "ghoul")
		G.after(2.2, function()
			me.lanterna = nil
		end, "ghoul")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.ghoulN = (rec.ghoulN or 0) + 1
			u.special = {
				every = 6,
				range = 32,
				pause = 2.1,
				next = G.now() + 0.5 + (rec.ghoulN - 1) * 3,
				fn = function(me, t)
					return hunt(me, t, rec)
				end,
			}
		end,
	}
end
