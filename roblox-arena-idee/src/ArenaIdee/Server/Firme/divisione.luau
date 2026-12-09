-- DIVISIONE (stella P, aura): "DIVISO DUE!" e i nemici attorno diventano piccoli, come sempre. In piu' sotto
-- il nemico piu' vicino si stende una PIZZA gigante tutta intera: "UNA PIZZA... PER QUANTI?". Una rotella
-- tagliapizza di luce la divide in due (la riga si accende prima), poi in quattro, poi in otto: ogni taglio
-- passa proprio sopra il nemico. Alla fine "UNA FETTA A TESTA!": gli otto spicchi schizzano via a raggiera
-- come frisbee e travolgono chi e' rimasto in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(240, 200, 120)
	local TOMATO = Color3.fromRGB(220, 60, 40)
	local RAD = 6

	local function share(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or TOMATO
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 120))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		local rz = CFrame.Angles(0, 0, math.pi / 2)
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.4, RAD * 2, RAD * 2), color = DOUGH, life = L, cf = CFrame.new(P + UP * 0.2) * rz })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.45, RAD * 1.75, RAD * 1.75), color = cR, life = L, cf = CFrame.new(P + UP * 0.25) * rz })
		S.say(P + UP * 5, "UNA PIZZA... PER QUANTI?", cR, 0.9)
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = c, neon = true, life = L, cf = CFrame.new(P - UP * 5) })
		-- un taglio: le righe si accendono (avviso), poi la rotella le percorre
		local function cut(when, angs, dmg, word)
			local lines = {}
			G.after(when - 0.55, function()
				if not (u.alive and base.Parent) then
					return
				end
				for i = 1, #angs do
					local a = angs[i]
					local v = CFrame.fromAxisAngle(UP, a):VectorToWorldSpace(d)
					local m = P + UP * 0.5
					lines[i] = { v = v, p = S.part({ size = Vector3.new(0.25, 0.1, RAD * 2), color = c, neon = true, transp = 0.6, life = L, cf = CFrame.lookAt(m, m + v) }) }
				end
			end, "divisione avviso")
			G.after(when, function()
				if not (u.alive and base.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = word, c = c, size = 1 })
				local seen = {}
				for i = 1, #lines do
					local ln = lines[i]
					ln.p.Transparency = 0
					local a0 = P - ln.v * RAD + UP * 1
					local b0 = P + ln.v * RAD + UP * 1
					if i == 1 then
						S.anim(0.25, function(a)
							if wheel.Parent then
								local p = a0:Lerp(b0, a)
								wheel.CFrame = CFrame.lookAt(p, p + ln.v) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 12, 0, 0)
							end
						end)
					end
					S.sweep(u, a0, b0, 1.5, dmg * k, { knock = 6, fx = item.fx, bag = bag }, seen)
				end
				S.fx("swing", { c = c, model = nil, arc = 360, n = 1, reach = RAD })
			end, "divisione taglio")
		end
		local q = math.pi / 4
		cut(0.6, { 0 }, 3, "DIVISO 2!")
		cut(1.3, { 2 * q }, 4, "DIVISO 4!")
		cut(2.0, { q, 3 * q }, 4, "DIVISO 8!")
		G.after(2.3, function()
			if base.Parent then
				S.say(P + UP * 5, "UNA FETTA A TESTA!", cR, 0.7)
				S.warn(P, RAD + 0.5, 0.6, cR)
			end
		end, "divisione fette")
		G.after(2.9, function()
			if not (u.alive and base.Parent) then
				return
			end
			S.remove(base)
			S.remove(top)
			S.remove(wheel)
			for i = 1, 8 do
				local v = CFrame.fromAxisAngle(UP, (i - 0.5) * q):VectorToWorldSpace(d)
				local sl = S.part({ shape = "Wedge", size = Vector3.new(0.5, 2.4, RAD - 0.5), color = cR, life = 1, cf = CFrame.lookAt(P + v * 3, P + v * 4) })
				S.anim(0.6, function(a)
					if sl.Parent then
						local p = P + v * (3 + 12 * a) + UP * (0.5 + 3 * a * (1 - a))
						sl.CFrame = CFrame.lookAt(p, p + v) * CFrame.Angles(0, a * 15, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(sl, 0.25)
				end)
			end
			S.hit(u, P, RAD + 0.5, 8 * k, { knock = 28, up = 6, fx = item.fx, bag = bag })
			S.show("confetti", P + UP * 2, { c = cR, c2 = DOUGH, n = 20 })
		end, "divisione finale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			share(ps, item)
		end,
	}
end
