-- SIRENA DELLA NAVE (stella R, force): il "TUUUUU!" del corno da nebbia che respinge tutti resta. Al primo
-- suono e poi ogni tanto, da lontano qualcuno risponde con una vocina: "pip!". Da una pozza accanto al nemico
-- affiora un RIMORCHIATORE piccolissimo coi copertoni sul muso, offesissimo: "PIP PIP!". Sbuffa dal fumaiolo,
-- la sua scia si segna per terra (l'avviso) e parte a tutto vapore: "BONK! RIMORCHIATO!", poi si rituffa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local TIRE = Color3.fromRGB(30, 30, 32)
	local WATER = Color3.fromRGB(70, 160, 230)

	local function tug(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.sirenaT = G.now() + 6
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P + side * 11
		local B = P - side * 5
		local go = -side
		local L = 3
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 7, 7), color = WATER, transp = 0.3, life = L })
		local hull = S.part({ size = Vector3.new(2.6, 1.6, 4), color = cR, life = L })
		local bow = S.part({ shape = "Wedge", size = Vector3.new(2.6, 1.6, 1.6), color = cR, life = L })
		local cabin = S.part({ size = Vector3.new(1.8, 1.4, 1.6), color = cW, life = L })
		local funnel = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.8, 0.8), color = cR, life = L })
		local tires = {}
		for i = 1, 2 do
			tires[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = TIRE, life = L })
		end
		local strip = S.part({ size = Vector3.new(3, 0.1, 16), color = c, neon = true, transp = 1, life = 2, cf = CFrame.lookAt(A:Lerp(B, 0.5) + UP * 0.1, B + UP * 0.1) })
		local st = { pos = A, y = -2.5, bob = 0, puff = 1 }
		S.loop(function(dt, t)
			if not hull.Parent then
				return false
			end
			pool.CFrame = CFrame.new(st.pos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			local f = S.face(st.pos + UP * (0.8 + st.y + math.sin(t * 8) * 0.12), go) * CFrame.Angles(math.sin(t * 5) * 0.06, 0, 0)
			hull.CFrame = f
			bow.CFrame = f * CFrame.new(0, 0, -2.8) * CFrame.Angles(0, math.pi, 0)
			cabin.CFrame = f * CFrame.new(0, 1.5, 0.6)
			funnel.Size = Vector3.new(1.4, 0.8 * st.puff, 0.8 * st.puff)
			funnel.CFrame = f * CFrame.new(0, 2.6, 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			tires[1].CFrame = f * CFrame.new(-0.9, 0, -3.3) * CFrame.Angles(0, math.pi / 2, 0)
			tires[2].CFrame = f * CFrame.new(0.9, 0, -3.3) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.show("label", G.pos(u) + UP * 7, { tx = "...UUUU!", c = cR, size = 1.1 })
		S.seq({
			{ 0.25, function()
				S.show("label", A + UP * 3, { tx = "pip!", c = cW, size = 0.5 })
				S.anim(0.35, function(a)
					st.y = -2.5 * (1 - S.ease.back(a))
				end)
			end },
			{ 0.7, function()
				S.say(cabin, "PIP PIP!", cR, 0.7)
				strip.Transparency = 0.6
				S.warn(P, 3.5, 0.9, c)
				S.anim(0.4, function(a)
					st.puff = 1 + math.sin(a * math.pi * 2) * 0.4
				end)
				S.show("smoke", A + UP * 4, { c = WHITE, n = 4 })
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				local seen = {}
				local last = st.pos
				S.anim(0.55, function(a)
					st.pos = A:Lerp(B, a)
					S.sweep(u, last + UP * 2, st.pos + UP * 2, 2.4, 10 * k, { knock = 40, up = 7, stun = 0.3, fx = item.fx, bag = bag }, seen)
					last = st.pos
				end)
			end },
			{ 1.6, function()
				S.show("label", P + UP * 6, { tx = "BONK! RIMORCHIATO!", c = cR, size = 1.1 })
				S.show("ring", P + UP, { c = WATER, r = 5 })
			end },
			{ 2.1, function()
				S.anim(0.4, function(a)
					st.y = -3 * a
				end)
				S.show("smoke", B + UP * 2, { c = WATER, n = 5 })
			end },
			{ 2.5, function()
				S.fade(pool, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.sirenaT or 0) then
				return
			end
			-- si aspetta che la spinta normale finisca, cosi' il rimorchiatore trova il nemico dov'e' adesso
			G.after(0.6, function()
				tug(ps, item, w)
			end, "sirena_della_nave")
		end,
	}
end
