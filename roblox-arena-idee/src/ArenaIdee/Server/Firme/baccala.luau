-- BACCALA' (stella J, melee): le stoccafissate surgelate restano. Al primo colpo e poi ogni quarto, il
-- pesce che hai in mano si SCONGELA: gocciola "PLIC... PLIC...", apre gli occhi "BLUB?!" e salta via da
-- solo fino al nemico. Li' si dimena e lo prende a codate, "SCIAF! SCIAF!", finche' non gli viene freddo:
-- "BRRR!". Dal terreno sale un blocco di ghiaccio che li SURGELA tutti e due, poi va in mille pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local DROP = Color3.fromRGB(120, 190, 255)

	local function scongelo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cI = G.fxColor(item.fx, ICE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local fish = S.model(item, { height = 3.2 })
		S.remove(fish, L)
		local st = { pos = G.pos(u) + d * 2 + UP * 2.5, flop = 0, roll = 0 }
		S.loop(function(dt, t)
			if not (fish and fish.Parent) then
				return false
			end
			S.place(fish, S.face(st.pos, right) * CFrame.Angles(0, st.flop, st.roll))
			return true
		end, L)
		S.say(fish, "PLIC... PLIC...", DROP, 0.6)
		S.show("sparkle", st.pos, { c = DROP, n = 6 })
		local T = P - d * 1.5
		S.seq({
			{ 0.45, function()
				if not (u.alive and e.alive) then
					return
				end
				S.say(fish, "BLUB?!", DROP, 0.6)
				S.warn(P, 3, 0.65, cI)
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(T + UP * 1, a) + UP * (6 * 4 * a * (1 - a))
					st.roll = a * math.pi * 2
				end, function()
					st.roll = math.pi / 2
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.flop = math.sin(a * math.pi) * 1.2
				end)
				S.show("label", P + UP * 5, { tx = "SCIAF!", c = DROP, size = 0.9 })
				S.hit(u, P, 3, 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = w })
				S.warn(P, 3, 0.55, cI)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.flop = -math.sin(a * math.pi) * 1.2
				end)
				S.show("label", P + UP * 5.5, { tx = "SCIAF!", c = DROP, size = 1 })
				S.hit(u, P, 3, 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = w })
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.say(fish, "BRRR!", cI, 0.6)
				S.warn(P, 4, 0.7, cI)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				local block = S.part({ size = Vector3.new(7, 0.2, 6), color = cI, mat = "Ice", transp = 0.35, life = 1.6 })
				S.anim(0.2, function(a)
					local h = 0.2 + 6.3 * S.ease.out(a)
					block.Size = Vector3.new(7, h, 6)
					block.CFrame = S.face(P - d * 0.7 + UP * (h / 2), d)
				end)
				S.show("label", P + UP * 8, { tx = "SURGELATO!", c = cI, size = 1.2 })
				S.hit(u, P, 4, 7 * k, { knock = 0, freeze = 1.1, fx = item.fx, bag = w })
				G.after(1.2, function()
					S.fx("pop", { c = cI, pos = P + UP * 3, r = 4 })
					S.show("label", P + UP * 6, { tx = "CRASH!", c = cI, size = 0.9 })
					S.show("glyphs", P + UP * 3, { tx = "*", c = cI, n = 8 })
					S.remove(block)
					if fish and fish.Parent then
						S.remove(fish)
					end
				end, "baccala ghiaccio")
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			scongelo(ps, item, w)
		end,
	}
end
