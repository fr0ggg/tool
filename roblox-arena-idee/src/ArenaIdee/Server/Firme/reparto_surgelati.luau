-- REPARTO SURGELATI (stella P, aura): il freddo della corsia attorno a te resta. In piu' ai due lati del
-- nemico spuntano due banchi frigo con le ante di vetro, che si spalancano: "CHIUDETE QUELLA PORTA!". Il
-- freddo gli si ammucchia addosso (nebbiolina e cerchio azzurro) e lo rallenta. Dallo scaffale in alto cade
-- un sacchettone di piselli surgelati che si strappa, "PISELLI!", e lo sommerge di palline verdi gelate.
-- Per finire le due ante sbattono insieme: "SLAM! CONGELATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local ICE = Color3.fromRGB(150, 215, 255)
	local PEA = Color3.fromRGB(110, 200, 70)

	local function aisle(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cI = item.colors[2] or ICE
		local c = G.fxColor(item.fx, cI)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local fr = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			local B = S.ground(P + side * s * 4.4)
			fr[i] = {
				F = CFrame.lookAt(B, B - side * s),
				body = S.part({ size = Vector3.new(3, 7, 2.4), color = cW, mat = "Metal", life = L }),
				glow = S.part({ size = Vector3.new(2.6, 6.2, 0.1), color = cI, neon = true, life = L }),
				door = S.part({ size = Vector3.new(2.8, 6.4, 0.15), color = cI, mat = "Glass", transp = 0.55, life = L }),
				s = s,
			}
		end
		local st = { sink = 8, ang = 0 }
		S.loop(function()
			if not fr[1].body.Parent then
				return false
			end
			for i = 1, 2 do
				local f = fr[i]
				local F = f.F * CFrame.new(0, -st.sink, 0)
				f.body.CFrame = F * CFrame.new(0, 3.5, 0)
				f.glow.CFrame = F * CFrame.new(0, 3.5, -1.22)
				local h = -1.4 * f.s
				f.door.CFrame = F * CFrame.new(h, 3.5, -1.3) * CFrame.Angles(0, st.ang * f.s * -1, 0) * CFrame.new(-h, 0, 0)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.sink = 8 * (1 - S.ease.back(a))
		end)
		S.say(P + UP * 9, "BRRR!", cI, 0.5)
		S.warn(P, 3.5, 0.8, c)
		local peas
		S.seq({
			{ 0.4, function()
				S.anim(0.3, function(a)
					st.ang = 1.9 * S.ease.out(a)
				end)
				S.say(P + UP * 9, "CHIUDETE QUELLA PORTA!", cW, 0.9)
				S.show("smoke", P + UP, { c = cI, n = 8 })
				S.show("meter", P + UP * 6, { tx = "FREDDO", c = cI, dur = 1.4 })
			end },
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BRINA!", c = cI, size = 0.8 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
			end },
			-- il sacchettone di piselli cade dallo scaffale
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.warn(P, 3, 0.7, PEA)
				peas = S.part({ size = Vector3.new(2.4, 3, 1), color = cW, mat = "Foil", life = L })
				S.fly(peas, P + UP * 14 + side * 2, P + UP * 2.5, 0.7, 1, nil, 2)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				if peas and peas.Parent then
					S.remove(peas)
				end
				S.show("label", P + UP * 6, { tx = "PISELLI!", c = PEA, size = 1 })
				S.show("props", P + UP * 2.5, { mode = "ball", c = PEA, n = 16, size = 0.4 })
				S.hit(u, P, 3, 5 * k, { knock = 6, slow = 2.5, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.warn(P, 4, 0.6, c)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.ang = 1.9 * (1 - a)
				end)
				S.show("label", P + UP * 7, { tx = "SLAM! CONGELATO!", c = cI, size = 1.2 })
				S.flash(P + UP * 2, cI, 5)
				S.hit(u, P, 4, 7 * k, { knock = 10, freeze = 1, fx = item.fx, bag = bag })
			end },
			{ 3.2, function()
				S.anim(0.45, function(a)
					st.sink = 8 * a
				end)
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
				aisle(ps, item)
			end, "reparto_surgelati")
		end,
	}
end
