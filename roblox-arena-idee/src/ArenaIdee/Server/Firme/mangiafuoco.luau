-- MANGIAFUOCO (stella J, shoot): le fiammate normali restano. Ogni tanto il mangiafuoco trattiene il fiato:
-- sopra la tua testa si gonfia una GUANCIONA rossa ("MMMH!") che diventa sempre piu' grossa e trema,
-- mentre davanti a terra si accende il ventaglio. Poi non ce la fa piu' e scoppia: "FUOOOOH!", un getto
-- di fuoco lunghissimo che spazza da sinistra a destra come un irrigatore. Finale: un colpo di tosse,
-- "COF!", e l'ultima favilla cade dritta sul nemico (cerchietto) con un piccolo scoppio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local RED = Color3.fromRGB(230, 50, 40)
	local YELLOW = Color3.fromRGB(255, 220, 80)

	local function breath(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local cheekC = item.colors[1] or RED
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local R = 18
		local cheek = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cheekC, life = 1.4 })
		local st = { s = 1.5 }
		S.loop(function(dt, t)
			if not (cheek.Parent and u.alive and u.root) then
				S.remove(cheek)
				return false
			end
			cheek.Size = Vector3.new(st.s, st.s * 0.9, st.s)
			cheek.Position = u.root.Position + UP * (3 + st.s / 2) + Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.06 * st.s
			return true
		end, 1.4)
		S.say(cheek, "MMMH!", cheekC, 0.9)
		S.anim(0.95, function(a)
			st.s = 1.5 + 2.8 * a
		end)
		local from = S.ground(G.pos(u))
		S.fx("cone", { c = c, dir = d, from = from + UP * 0.2, range = R })
		S.warn(from + d * (R * 0.6), 7, 1.0, c)
		local jet = S.part({ size = Vector3.new(1.4, 1.4, R), color = YELLOW, neon = true, transp = 0.2, life = 1.8 })
		jet.Transparency = 1
		local seen = {}
		S.seq({
			{ 1.0, function()
				if not (u.alive and u.root) then
					S.remove(jet)
					return
				end
				S.fx("pop", { c = cheekC, pos = cheek.Position, r = 2 })
				S.remove(cheek)
				S.show("label", G.pos(u) + UP * 6, { tx = "FUOOOOH!", c = c, size = 1.2 })
				jet.Transparency = 0.2
				local O = u.root.Position + UP * 1.2
				S.anim(0.55, function(a)
					if not (jet.Parent and u.alive) then
						return
					end
					local yaw = math.rad(-30 + 60 * a)
					local dv = CFrame.Angles(0, yaw, 0):VectorToWorldSpace(d)
					local b = O + dv * R
					jet.CFrame = CFrame.lookAt((O + b) / 2, b)
					jet.Size = Vector3.new(1.4 + math.sin(a * 30) * 0.3, 1.4, R)
					S.sweep(u, O, b, 1.6, 9 * k, { burn = 2, knock = 15, fx = item.fx, bag = w }, seen)
				end, function()
					S.fade(jet, 0.2)
				end)
			end },
			-- tosse e ultima favilla
			{ 1.65, function()
				if not u.alive then
					return
				end
				local tgt = S.enemy(u, 40)
				local T = S.ground(tgt and G.pos(tgt) or P)
				S.say(u.model, "COF!", Color3.fromRGB(80, 80, 80), 0.5)
				S.show("smoke", G.pos(u) + UP * 3, { c = Color3.fromRGB(60, 60, 60), n = 4, r = 1 })
				S.warn(T, 3, 0.6, RED)
				local spark = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 1 })
				S.fly(spark, G.pos(u) + UP * 3, T + UP * 0.4, 0.6, 5, function()
					S.remove(spark)
					if u.alive then
						S.fx("blast", { c = c, pos = T + UP, r = 3 })
						S.hit(u, T, 3, 4 * k, { knock = 12, burn = 1.5, fx = item.fx, bag = w })
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 or G.now() - (w.fuoT or -10) < 4 then
				return
			end
			w.fuoT = G.now()
			breath(ps, item, w)
		end,
	}
end
