-- LASSI (stella T, buff): lo yogurt fresco al mango che ti pulisce dai malanni e ti cura resta. In piu' accanto
-- al nemico spunta un bicchierone di lassi con la cannuccia, che si agita da solo: "SHAKE SHAKE!". La crema
-- monta, monta, trabocca e i fiocchi di schiuma rotolano giu' tutti attorno al nemico (il cerchio avvisa):
-- "CREMOSO!", e lui resta impastato. Poi i fiocchi si raccolgono sotto di lui in una nuvola di yogurt
-- soffice che lo solleva piano: "LEGGERO LEGGERO!"... e lo lascia cadere: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 245, 220)
	local MANGO = Color3.fromRGB(255, 170, 50)
	local GLASS = Color3.fromRGB(220, 235, 245)
	local NF = 6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CREAM
		local cM = item.colors[2] or MANGO
		local c = G.fxColor(item.fx, cM)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 4.5)
		local L = 3.2
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(5, 2.6, 2.6), color = GLASS, transp = 0.45, mat = "Glass", life = L })
		local drink = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 2.3, 2.3), color = cM, life = L })
		local straw = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = Color3.fromRGB(255, 255, 255), life = L })
		local foam = {}
		for i = 1, NF do
			foam[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cC, life = L }), pos = B + UP * 5, s = 0.4 }
		end
		-- wob = il bicchiere che si agita, up = la crema che monta in cima
		local st = { wob = 0, up = 0 }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local cf = CFrame.new(B + UP * 2.5) * CFrame.Angles(math.sin(t * 22) * st.wob, 0, math.cos(t * 19) * st.wob)
			glass.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			drink.CFrame = cf * CFrame.new(0, -0.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
			straw.CFrame = cf * CFrame.new(0.5, 2.4, 0) * CFrame.Angles(0, 0, math.pi / 2 - 0.3)
			for i = 1, NF do
				local f = foam[i]
				f.p.Size = Vector3.new(f.s, f.s * 0.85, f.s)
				f.p.CFrame = CFrame.new(f.pos)
			end
			return u.alive
		end, L)
		S.say(B + UP * 6, "SHAKE SHAKE!", cM, 0.6)
		S.anim(0.6, function(a)
			st.wob = 0.18 * math.sin(a * math.pi)
			for i = 1, NF do
				local f = foam[i]
				f.s = 0.4 + 1.2 * a
				f.pos = B + UP * (5 + a * 0.8) + Vector3.new(math.cos(i), 0, math.sin(i)) * 0.6 * a
			end
		end)
		local ring = {}
		S.seq({
			{ 0.6, function()
				S.warn(P, 3.6, 0.7, c)
				for i = 1, NF do
					local f = foam[i]
					local an = (i - 1) * math.pi * 2 / NF
					ring[i] = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.4 + UP * 0.9
					local from = f.pos
					G.after((i - 1) * 0.05, function()
						S.anim(0.4, function(a)
							f.pos = from:Lerp(ring[i], a) + UP * (2.5 * math.sin(a * math.pi))
							f.s = 1.6 + 0.6 * a
						end)
					end, "lassi schiuma")
				end
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CREMOSO!", c = cC, size = 1.1 })
				S.hit(u, P, 3.6, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				P = S.ground((e.alive and G.pos(e)) or P)
				S.warn(P, 3, 0.65, c)
				for i = 1, NF do
					local f = foam[i]
					local from = f.pos
					S.anim(0.5, function(a)
						f.pos = from:Lerp(P + UP * 0.6, S.ease.inOut(a))
						f.s = 2.2 + 0.8 * a
					end)
				end
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "LEGGERO LEGGERO!", cC, 0.7)
				S.show("smoke", P + UP, { c = cC, c2 = cM, n = 10, r = 3 })
				for i = 1, NF do
					local f = foam[i]
					local from = f.pos
					S.anim(0.6, function(a)
						f.pos = from + UP * 6 * S.ease.out(a) + Vector3.new(math.cos(i * 1.7), 0, math.sin(i * 1.7)) * 1.2 * a
					end)
				end
				S.hit(u, P, 3, 6 * k, { knock = 4, up = 28, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.show("label", P + UP * 3, { tx = "PLOF!", c = cM, size = 1 })
				S.fade(glass, 0.35)
				S.fade(drink, 0.35)
				S.fade(straw, 0.35)
				for i = 1, NF do
					S.fade(foam[i].p, 0.35)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "lassi")
		end,
	}
end
