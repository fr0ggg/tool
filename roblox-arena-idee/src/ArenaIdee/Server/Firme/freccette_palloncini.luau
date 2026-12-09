-- FRECCETTE AI PALLONCINI (stella O, shoot): le tre freccette insieme che fanno POP restano. Al primo tiro e
-- poi ogni sei, al nemico si legano QUATTRO PALLONCINI: "PALLONCINI IN REGALO!". Si gonfiano e lo tirano su
-- per aria, "SU SU SU!" (il cerchio e' l'avviso), poi da te partono le freccette e li scoppiano uno a uno:
-- "POP! POP! POP!", ogni scoppio un pizzico. L'ultimo, il palloncino grosso, fa "BANG!" e lo butta giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 45, 55)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local BLUE = Color3.fromRGB(60, 130, 255)
	local GREEN = Color3.fromRGB(70, 200, 90)
	local STRING = Color3.fromRGB(240, 240, 240)
	local DART = Color3.fromRGB(60, 60, 70)

	local function balloons(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.fpT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or RED, item.colors[2] or YELLOW, BLUE, GREEN }
		local c = G.fxColor(item.fx, YELLOW)
		local P = S.ground(G.pos(e))
		local L = 2.8
		local bl, str, spots = {}, {}, {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + 0.4
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * ((i == 4) and 0 or 1.9) + UP * (7.5 + ((i == 4) and 2 or i * 0.5))
			local sz = (i == 4) and 3.2 or 2.2
			bl[i] = S.part({ shape = "Ball", size = Vector3.new(sz, sz * 1.15, sz), color = cols[i], mat = "SmoothPlastic", life = L })
			str[i] = S.part({ size = Vector3.new(0.08, 0.08, 1), color = STRING, life = L })
		end
		local st = { inf = 0.1 }
		S.loop(function(dt, t)
			if not bl[4].Parent then
				return false
			end
			local knot = P + UP * 3.4
			for i = 1, 4 do
				if bl[i].Parent then
					local sz = ((i == 4) and 3.2 or 2.2) * st.inf
					local pos = knot:Lerp(spots[i], st.inf) + Vector3.new(math.sin(t * 3 + i) * 0.3, math.sin(t * 4 + i) * 0.25, 0)
					bl[i].Size = Vector3.new(sz, sz * 1.15, sz)
					bl[i].CFrame = CFrame.new(pos)
					local len = (pos - knot).Magnitude
					str[i].Size = Vector3.new(0.08, 0.08, math.max(0.1, len))
					str[i].CFrame = CFrame.lookAt(knot:Lerp(pos, 0.5), pos)
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 11, "PALLONCINI IN REGALO!", cols[2], 0.8)
		S.anim(0.5, function(a)
			st.inf = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, 3.4, 0.9, c)
		local function pop(i, at, dmg, last)
			G.after(at, function()
				if not (u.alive and u.root) then
					return
				end
				local from = u.root.Position + UP
				local dart = S.part({ size = Vector3.new(0.25, 0.25, 1.4), color = DART, mat = "Metal", life = 0.5 })
				S.fly(dart, from, bl[i].Position, 0.25, 1, function()
					S.remove(dart)
					if not (u.alive and bl[i].Parent) then
						return
					end
					local bp = bl[i].Position
					S.remove(bl[i])
					S.fade(str[i], 0.2)
					S.show("label", bp + UP, { tx = last and "BANG!" or "POP!", c = cols[i], size = last and 1.4 or 0.8 })
					S.show("sparkle", bp, { c = cols[i], n = last and 12 or 5 })
					if last then
						S.show("confetti", bp, { c = cols[1], c2 = cols[2], n = 14 })
						S.hit(u, P, 3.4, dmg * k, { knock = 14, stun = 0.6, fx = item.fx, bag = bag })
						S.say(P + UP * 6, "QUATTRO SU QUATTRO!", c, 0.6)
					else
						S.hit(u, P, 3.4, dmg * k, { knock = 3, fx = item.fx, bag = bag })
					end
				end)
			end, "freccetta palloncino")
		end
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SU SU SU!", c = cols[3], size = 0.9 })
				S.hit(u, P, 3.4, 2 * k, { knock = 0, up = 20, fx = item.fx, bag = bag })
				S.warn(P, 3.4, 1.15, c)
			end },
		})
		pop(1, 1.25, 3)
		pop(2, 1.5, 3)
		pop(3, 1.75, 3)
		pop(4, 2.0, 6, true)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.fpT or 0) then
				return
			end
			balloons(ps, item, w)
		end,
	}
end
