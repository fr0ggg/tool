-- LAVASCIUGA (stella N, mount): la lavasciuga corre e spruzza come sempre. Ogni tanto sotto il nemico si
-- allarga una grossa MACCHIA DI FANGO: "CHE SPORCO!". La lavasciuga si arrabbia e la pulisce come si
-- deve, a righe come un campo da calcio: tre passate avanti e indietro (le corsie si accendono prima),
-- e ogni riga pulita brilla mentre chi c'e' sopra viene spazzato via. Finito, il pavimento luccica tutto:
-- "PAVIMENTO LUCIDATO!", e chi e' rimasto sulla macchia scivola e vola via in un lampo di scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 45)
	local CLEAN = Color3.fromRGB(190, 240, 255)
	local OFF = 3.2
	local HALF = 7

	local function scrub(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(60, 110, 220)
		local c = G.fxColor(item.fx, CLEAN)
		S.hold(me, 3.3)
		local M = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local mud = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = MUD, life = L })
		local mud2 = S.part({ shape = "Cylinder", size = Vector3.new(0.14, 1, 1), color = Color3.fromRGB(85, 55, 30), life = L })
		local st = { mud = 1, y = me.pos.Y - M.Y }
		S.loop(function()
			if not mud.Parent then
				return false
			end
			local r = st.mud
			mud.Size = Vector3.new(0.12, r * 2 * HALF * 0.85, r * 2 * HALF * 0.85)
			mud.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			mud2.Size = Vector3.new(0.14, r * 5, r * 4)
			mud2.CFrame = CFrame.new(P + side * 2 + d * 1.5 + UP * 0.09) * CFrame.Angles(0, 0.6, math.pi / 2)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.mud = 0.2 + 0.8 * S.ease.back(a)
		end)
		S.say(P + UP * 6, "CHE SPORCO!", MUD, 0.7)
		S.say(model, "GRRR... PULIZIA!", cB, 0.6)
		-- tre corsie a zig-zag (come un tosaerba): offset laterale, verso
		local lanes = { { -OFF, 1 }, { 0, -1 }, { OFF, 1 } }
		local glow = {}
		for i = 1, 3 do
			local ln = lanes[i]
			local mid = P + side * ln[1] + UP * 0.15
			glow[i] = S.part({ size = Vector3.new(2.6, 0.1, HALF * 2), cf = CFrame.lookAt(mid, mid + d), color = c, neon = true, transp = 0.6, life = L })
		end
		local function drive(from, to, time, hit, i)
			local seen = {}
			local prev = from
			me.facing = G.flatDir(from, to)
			S.anim(time, function(a)
				if not (me.alive and S.alive(rec)) then
					return
				end
				local cur = from:Lerp(to, a)
				me.pos = cur + UP * st.y
				if hit then
					S.sweep(me, prev, cur, 2.2, 3 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec }, seen)
				end
				prev = cur
			end, function()
				if hit and glow[i] and glow[i].Parent then
					glow[i].Transparency = 0.2
					glow[i].Color = CLEAN
					S.show("sparkle", P + side * lanes[i][1] + UP, { c = CLEAN, n = 6 })
				end
			end)
		end
		local function laneEnd(i, s)
			return P + side * lanes[i][1] + d * HALF * s
		end
		drive(M, laneEnd(1, -1), 0.55, false)
		S.seq({
			{ 0.7, function()
				drive(laneEnd(1, -1), laneEnd(1, 1), 0.45, true, 1)
			end },
			{ 1.15, function()
				drive(laneEnd(1, 1), laneEnd(2, 1), 0.15, false)
			end },
			{ 1.3, function()
				drive(laneEnd(2, 1), laneEnd(2, -1), 0.45, true, 2)
			end },
			{ 1.75, function()
				drive(laneEnd(2, -1), laneEnd(3, -1), 0.15, false)
			end },
			{ 1.9, function()
				drive(laneEnd(3, -1), laneEnd(3, 1), 0.45, true, 3)
				S.warn(P, 6, 0.75, c)
			end },
			{ 2.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PAVIMENTO LUCIDATO!", c = cB, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = CLEAN, n = 16 })
				S.show("ring", P + UP * 0.3, { c = CLEAN, r = 7 })
				S.hit(me, P, 6, 6 * k, { knock = 18, up = 12, stun = 0.4, fx = item.fx, bag = rec })
				S.fade(mud, 0.4)
				S.fade(mud2, 0.3)
				for i = 1, 3 do
					S.fade(glow[i], 0.5)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 26,
				pause = 3.3,
				next = G.now() + 0.3,
				fn = function(me, t)
					return scrub(me, t, rec)
				end,
			}
		end,
	}
end
