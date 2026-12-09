-- RETE (stella S, trap): la rete che impiglia chi ci passa sopra resta. In piu' accanto al nemico cade
-- una RETINA DELLA SPESA gigante piena di arance: "ARANCE FRESCHE!". Il nodo in fondo si scioglie e le
-- arance rotolano a valanga dritte su di lui (il cerchio avvisa): "TUM TUM TUM!". Poi la retina vuota gli
-- vola addosso e lo impacchetta: "IMBUSTATO!". E come al mercato c'e' sempre il regalo: "UNA IN OMAGGIO!",
-- dal cielo cala un'arancia GIGANTE che gli rimbalza in testa: "ABBONDANTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NET = Color3.fromRGB(230, 120, 40)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local LEAF = Color3.fromRGB(70, 160, 60)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or NET
		local c = G.fxColor(item.fx, ORANGE)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local Bg = S.ground(P + side * 8)
		local L = 3.9
		local bag = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = cN, mat = "Fabric", transp = 0.45, life = L, cf = CFrame.new(Bg + UP * 16) })
		local knot = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cN, mat = "Fabric", life = L })
		local oranges = {}
		for i = 1, 5 do
			oranges[i] = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = ORANGE, mat = "Sand", life = L })
		end
		local inside = { Vector3.new(0, 1, 0), Vector3.new(0.8, 2, 0.5), Vector3.new(-0.8, 2, -0.4), Vector3.new(0.4, 3, -0.7), Vector3.new(-0.5, 3, 0.7) }
		local st = { bp = Bg + UP * 16, follow = false }
		local roll = {}
		S.loop(function(dt, t)
			if not bag.Parent then
				return false
			end
			if st.follow and e and e.alive then
				st.bp = G.pos(e) - UP * 2.5
			end
			bag.CFrame = CFrame.new(st.bp + UP * 2.5)
			knot.CFrame = CFrame.new(st.bp + UP * 0.2 - side * 2.3)
			for i = 1, 5 do
				if not roll[i] then
					oranges[i].CFrame = CFrame.new(st.bp + inside[i])
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.bp = Bg + UP * 16 * (1 - a * a)
		end, function()
			S.show("label", Bg + UP * 6, { tx = "TUNF!", c = cN, size = 0.8 })
			S.say(bag, "ARANCE FRESCHE!", ORANGE, 0.8)
		end)
		local seen = {}
		S.seq({
			{ 0.5, function()
				S.warn(P, 4.5, 0.85, c)
				S.say(knot, "SNODO!", cN, 0.5)
				knot.Transparency = 1
			end },
			{ 0.75, function()
				for i = 1, 5 do
					G.after((i - 1) * 0.08, function()
						roll[i] = true
						local o = oranges[i]
						local A = o.Position
						local off = (i - 3) * 0.9
						local Zt = S.ground(P - side * 5 + d * off) + UP * 0.85
						local last = A
						S.anim(0.6, function(a)
							local p = A:Lerp(Zt, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 1.2 * (1 - a)
							o.CFrame = CFrame.new(p) * CFrame.Angles(a * 9, 0, a * 4)
							if u.alive then
								S.sweep(u, last + UP * 1.5, p + UP * 1.5, 1.8, 6 * k, { knock = 9, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end)
					end, "rete arancia")
				end
			end },
			{ 1.2, function()
				S.show("label", P + UP * 6, { tx = "TUM TUM TUM!", c = ORANGE, size = 1 })
			end },
			{ 1.55, function()
				local P1 = (e and e.alive) and S.ground(G.pos(e)) or P
				S.warn(P1, 3.5, 0.6, cN)
				local b0 = st.bp
				S.anim(0.55, function(a)
					st.bp = b0:Lerp(P1 - UP * 0.5, a) + UP * 6 * a * (1 - a)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local n = S.hit(u, P1, 3.5, 2 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
					if n > 0 then
						st.follow = true
						S.say(bag, "IMBUSTATO!", cN, 0.7)
					end
					bag.Size = Vector3.new(6, 6, 6)
				end)
			end },
			{ 2.15, function()
				local P2 = (e and e.alive) and S.ground(G.pos(e)) or P
				S.say(P2 + UP * 8, "UNA IN OMAGGIO!", LEAF, 0.7)
				S.warn(P2, 4.5, 0.75, c)
				local big = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = ORANGE, mat = "Sand", life = 1.6 })
				local leaf = S.part({ size = Vector3.new(1.4, 0.2, 0.8), color = LEAF, life = 1.6 })
				S.anim(0.75, function(a)
					local p = P2 + UP * (2.5 + 20 * (1 - a * a))
					big.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 3, 0)
					leaf.CFrame = big.CFrame * CFrame.new(0.4, 2.6, 0) * CFrame.Angles(0, 0, 0.4)
				end, function()
					st.follow = false
					if S.alive(rec) and u.alive then
						S.show("label", P2 + UP * 7, { tx = "ABBONDANTE!", c = ORANGE, size = 1.3 })
						S.fx("thud", { pos = P2, r = 5 })
						S.hit(u, P2, 4.5, 9 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
					end
					local q = big.Position
					S.anim(0.6, function(a)
						local p = q + side * 8 * a + UP * 5 * math.sin(a * math.pi)
						big.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, -a * 5)
						leaf.CFrame = big.CFrame * CFrame.new(0.4, 2.6, 0)
					end, function()
						S.fade(big, 0.2)
						S.fade(leaf, 0.2)
					end)
				end)
			end },
			{ 3.4, function()
				S.fade(bag, 0.3)
				for i = 1, 5 do
					S.fade(oranges[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "rete")
		end,
	}
end
