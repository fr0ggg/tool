-- ESCURSIONE (stella K, buff): passo da escursionista, gambe forti e fiato che torna, come sempre. In piu'
-- accanto a te spunta il cartello del sentiero bianco e rosso che punta il nemico: "VETTA: 5 MINUTI!". I
-- sassi del prato saltano su e si impilano uno sopra l'altro IN TESTA al nemico (cerchio d'avviso), "TOC,
-- TOC, TOC!", come l'ometto di pietre che segna la via. In cima la bandierina... poi la pila crolla: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local STONE = Color3.fromRGB(140, 140, 135)

	local function cairn(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 15))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il cartello: palo, freccia bianca e rossa
		local A = O + side * 2.5
		local pole = S.part({ size = Vector3.new(0.35, 5, 0.35), color = WOOD, mat = "Wood", life = 3.4, cf = CFrame.new(A + UP * 2.5) })
		local arrow = S.part({ size = Vector3.new(0.2, 0.9, 2.6), color = WHITE, life = 3.4, cf = S.face(A + UP * 4.4 + d * 1.2, d) })
		local stripe = S.part({ size = Vector3.new(0.22, 0.3, 2.62), color = cR, life = 3.4, cf = S.face(A + UP * 4.4 + d * 1.2, d) })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.9, 0.8), color = cR, life = 3.4,
			cf = S.face(A + UP * 4.4 + d * 2.9, d) * CFrame.Angles(math.pi / 2, 0, 0) })
		S.say(arrow, "VETTA: 5 MINUTI!", cR, 0.9)
		S.show("glyphs", A + UP * 6, { tx = "?", c = WHITE, n = 3, mode = "rise", dur = 0.8 })
		-- l'ometto di pietre: quattro sassi sempre piu' piccoli
		local HEAD = 5.4
		local stones = {}
		local sizes = { Vector3.new(2.2, 0.7, 1.8), Vector3.new(1.8, 0.6, 1.5), Vector3.new(1.4, 0.55, 1.2), Vector3.new(1, 0.5, 0.9) }
		local hy = { 0, 0.65, 1.25, 1.8 }
		for i = 1, 4 do
			stones[i] = S.part({ size = sizes[i], color = item.colors[1] or STONE, mat = "Slate", life = 3.4,
				cf = CFrame.new(P + Vector3.new(math.cos(i * 1.9), 0, math.sin(i * 1.9)) * 7) })
		end
		S.warn(P, 3, 1.0, c)
		for i = 1, 4 do
			G.after(0.2 + (i - 1) * 0.3, function()
				local s = stones[i]
				if not s.Parent then
					return
				end
				local to = P + UP * (HEAD + hy[i])
				S.fly(s, s.Position, to, 0.8, 4, function()
					if not s.Parent then
						return
					end
					s.CFrame = CFrame.new(to) * CFrame.Angles(0, i * 0.7, 0)
					if i < 4 and u.alive then
						S.show("label", to + UP * 2, { tx = "TOC!", c = WHITE, size = 0.6 + i * 0.1 })
						S.hit(u, P, 3, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
					end
				end)
			end, "escursione sasso")
		end
		local flag = {}
		S.seq({
			{ 2.0, function()
				if not u.alive then
					return
				end
				local top = P + UP * (HEAD + 2.1)
				flag[1] = S.part({ size = Vector3.new(0.12, 1.6, 0.12), color = WOOD, life = 1.4, cf = CFrame.new(top + UP * 0.8) })
				flag[2] = S.part({ size = Vector3.new(0.08, 0.6, 0.9), color = cR, life = 1.4, cf = S.face(top + UP * 1.3 + side * 0.45, side) })
				S.say(top + UP * 2, "OMETTO! IN VETTA!", cR, 0.6)
				S.warn(P, 4, 0.6, c)
				-- la pila trema
				S.anim(0.55, function(a)
					for i = 1, 4 do
						if stones[i].Parent then
							local wob = math.sin(a * 30 + i) * 0.25 * a * i
							stones[i].CFrame = CFrame.new(P + UP * (HEAD + hy[i]) + side * wob) * CFrame.Angles(0, i * 0.7, wob * 0.3)
						end
					end
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "CRAC!", c = cR, size = 1.4 })
				S.show("smoke", P + UP, { c = STONE, n = 6, r = 3 })
				S.shake(P, 0.7)
				S.hit(u, P, 4.5, 7 * k, { knock = 26, up = 10, stun = 0.4, fx = item.fx, bag = bag })
				for i = 1, 4 do
					local s = stones[i]
					if s.Parent then
						local a = i * 1.6
						local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (3 + i)) + UP * 0.3
						S.fly(s, s.Position, to, 0.45, 2, function()
							S.fade(s, 0.4)
						end, 2)
					end
				end
				for i = 1, #flag do
					S.fade(flag[i], 0.3)
				end
				S.fade(pole, 0.4)
				S.fade(arrow, 0.4)
				S.fade(stripe, 0.4)
				S.fade(tip, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cairn(ps, item)
		end,
	}
end
