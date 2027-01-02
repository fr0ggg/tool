-- BANDANA (stella L, buff): ogni colpo ti ridà un po' di vita, come sempre. In piu' la bandana si slega
-- e ti sventola alle spalle come una bandierina: i pallini bianchi del disegno si staccano uno a uno,
-- "PLIC! PLOC!", e piovono a ondate sul nemico (prima il cerchio d'avviso). Ogni pallino che colpisce
-- torna da te come un cuoricino che cura. Alla fine la bandana vuota fa "SVENTOLA!" e se ne vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local HEART = Color3.fromRGB(255, 90, 130)
	local N = 6

	local function flutter(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local cDot = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cB)
		local T = 3.8
		local scarf = S.part({ size = Vector3.new(5, 5, 0.2), color = cB, mat = "Fabric", life = T })
		local dots = {}
		local offs = {}
		for i = 1, N do
			offs[i] = Vector3.new(((i - 1) % 3 - 1) * 1.5, (i <= 3) and 1 or -1, -0.15)
			dots[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cDot, life = T }), free = false }
		end
		local st = { wave = 1 }
		S.loop(function(dt, t)
			if not (scarf.Parent and u.alive and u.root) then
				return false
			end
			local back = u.root.CFrame * CFrame.new(0, 5.5, 2.2)
			local cf = back * CFrame.Angles(math.sin(t * 9) * 0.25 * st.wave, math.sin(t * 5) * 0.2, math.sin(t * 7) * 0.08)
			scarf.CFrame = cf
			for i = 1, N do
				if not dots[i].free and dots[i].p.Parent then
					dots[i].p.CFrame = cf * CFrame.new(offs[i])
				end
			end
			return t < T - 0.1
		end, T)
		S.say(scarf, "PRONTA!", cB, 0.7)
		local function wave(first, tWarn)
			G.after(tWarn, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 4.5, 0.85, c)
				for j = 0, 2 do
					local dt0 = 0.25 + j * 0.08
					G.after(dt0, function()
						local dd = dots[first + j]
						if not (dd and dd.p.Parent) then
							return
						end
						dd.free = true
						S.say(dd.p, (j % 2 == 0) and "PLIC!" or "PLOC!", cDot, 0.4)
						local to = P + Vector3.new(math.cos(j * 2.1) * 1.4, 0.5, math.sin(j * 2.1) * 1.4)
						S.fly(dd.p, dd.p.Position, to, 0.6 - j * 0.08, 6, function()
							S.fade(dd.p, 0.2)
						end)
					end, "bandana pallino")
				end
				G.after(0.88, function()
					if not u.alive then
						return
					end
					S.show("props", P + UP, { c = cDot, n = 6, mode = "ball" })
					local _, list = S.hit(u, P, 4.5, (first == 1 and 6 or 7) * k, { knock = 10, up = first == 1 and 0 or 8, fx = item.fx, bag = bag })
					for i = 1, #list do
						local h = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = HEART, neon = true, life = 1.2 })
						local from = G.pos(list[i].u) + UP * 2
						S.fly(h, from, G.pos(u) + UP * 2, 0.5, 4, function()
							if u.alive then
								G.heal(u, 4 * math.min(k, 1.5), u)
								S.show("glyphs", u, { tx = "♥", c = HEART, n = 3 })
							end
							S.remove(h)
						end)
					end
				end, "bandana colpo")
			end, "bandana onda")
		end
		wave(1, 0.5)
		wave(4, 1.6)
		G.after(2.9, function()
			if not scarf.Parent then
				return
			end
			st.wave = 3
			S.say(scarf, "SVENTOLA!", cB, 0.8)
			S.show("smoke", scarf.Position, { c = cB, n = 4 })
			G.after(0.5, function()
				if scarf.Parent then
					S.fade(scarf, 0.4)
				end
			end, "bandana fine")
		end, "bandana sventola")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				flutter(ps, item)
			end, "bandana")
		end,
	}
end
