-- QUAD (stella E, cavalcatura): carica come sempre, ma ogni tanto si pianta, sgasa ("BRAP-BRAP!") e
-- le ruote dietro scavano sputando sabbia all'indietro mentre si impenna: e' l'avviso, con la corsia di
-- sabbia segnata davanti. Poi ricade di botto ("SBAM!") e dal muso parte un'onda di sabbia vera, una duna
-- che corre in avanti crescendo e travolge chi trova, lasciando dietro di se' tre mucchietti di sabbia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 130)
	local EXHAUST = Color3.fromRGB(90, 90, 95)

	local function tilt(me, dur, deg, h)
		local model = me.model
		S.anim(dur, function(a)
			if not (me.alive and model.Parent) then
				return
			end
			local up = math.sin(math.min(1, a * 1.5) * math.pi * 0.5) * (1 - math.max(0, a - 0.85) / 0.15)
			local base = S.face(me.pos + UP * (me.hover or 0), me.facing or Vector3.new(0, 0, -1))
			S.place(model, base * CFrame.new(0, 0, h * 0.45) * CFrame.Angles(math.rad(deg) * up, 0, 0) * CFrame.new(0, 0, -h * 0.45))
		end)
	end

	local function wave(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sand = G.fxColor(item.fx, SAND)
		local h = math.clamp(me.height or 3, 2, 8)
		S.hold(me, 2.6)
		local from = S.ground(me.pos)
		local d = G.flatDir(from, G.pos(t))
		local L = math.clamp((G.pos(t) - from).Magnitude + 6, 12, 22)
		me.facing = d
		S.say(model, "BRAP-BRAP!", item.colors[1] or Color3.fromRGB(230, 60, 50), 0.9)
		tilt(me, 1.0, 35, h)
		for i = 1, 4 do
			S.warn(S.ground(from + d * (L * i / 4)), 3.2, 0.9, sand)
		end
		-- sabbia sputata all'indietro dalle ruote che scavano
		S.loop(function(dt, tt)
			if not me.alive or tt > 0.9 then
				return false
			end
			if math.random() < 0.3 then
				S.fx("poof", { pos = me.pos - d * (h * 0.6), r = 1.5, c = sand })
				S.fx("poof", { pos = me.pos - d * (h * 0.3) + UP * h * 0.5, r = 0.8, c = EXHAUST })
			end
			return true
		end, 1)
		S.seq({
			{ 1.0, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.say(model, "SBAM!", sand, 0.6)
				S.shake(from, 1.5)
				S.fx("thud", { pos = from + d * h * 0.5, r = 3 })
				local dune = S.part({ shape = "Wedge", size = Vector3.new(5, 1, 2.5), color = sand, mat = "Sand", life = 1.5 })
				local seen = {}
				local prev = from + d * (h * 0.5)
				local piles = 0
				S.anim(0.7, function(a)
					if not dune.Parent then
						return
					end
					local p = S.ground(from + d * (h * 0.5 + (L - h * 0.5) * a))
					local hh = 1 + a * 2.5
					dune.Size = Vector3.new(5 + a * 2, hh, 2.5 + a)
					-- la cresta guarda in avanti
					dune.CFrame = CFrame.lookAt(p + UP * hh / 2, p + UP * hh / 2 - d)
					if a > (piles + 1) * 0.3 and piles < 3 then
						piles = piles + 1
						local pile = S.part({ shape = "Ball", size = Vector3.new(2, 0.8, 2), color = sand, mat = "Sand", cf = CFrame.new(p + UP * 0.2), life = 2.5 })
						S.fade(pile, 2.4)
					end
					if me.alive then
						local got = S.sweep(me, prev + UP, p + UP, 3, 11 * k, { knock = 55, up = 20, fx = item.fx, bag = rec }, seen)
						for i = 1, #got do
							S.show("label", got[i], { tx = "INSABBIATO!", c = sand })
						end
					end
					prev = p
				end, function()
					S.show("smoke", S.ground(from + d * L), { c = sand, n = 8, dur = 1 })
					S.fade(dune, 0.4)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 22, pause = 2.6, fn = function(me, t)
				return wave(me, t, rec)
			end }
		end,
	}
end
