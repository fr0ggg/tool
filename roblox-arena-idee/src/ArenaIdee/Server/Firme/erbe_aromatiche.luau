-- ERBE AROMATICHE (stella T, buff): annusi il vasetto di erbette, ti senti meglio e corri piu' svelto, come
-- sempre. In piu' accanto al nemico atterra un vasetto di coccio con un ciuffo di menta e timo che si guarda
-- attorno: "QUI C'E' POSTO!". Le sue radici corrono sotto terra in tutte le direzioni come fili verdi, e
-- dove arrivano spuntano ciuffetti nuovi tutti attorno a lui: "SI ALLARGANO!" (il prato che cresce e'
-- l'avviso). Il nemico resta impantanato tra le foglioline che fanno il solletico, finche' tutti i ciuffi si
-- drizzano insieme altissimi: "TUTTO UN ORTO!", e un anello di brezza profumata lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local LEAF2 = Color3.fromRGB(140, 200, 90)
	local POT = Color3.fromRGB(180, 90, 55)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local NT = 6
	local RT = 3.2

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, 0.12, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEAF
		local cP = item.colors[2] or POT
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P - side * 5)
		local L = 3.1
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 2, 2), color = cP, mat = "Slate", life = L, cf = CFrame.new(B + UP * 14) * ROT })
		local bush = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.8, 2.2), color = cL, mat = "Grass", life = L, cf = CFrame.new(B + UP * 15.5) })
		local lawn = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.5, 0.5), color = LEAF2, mat = "Grass", life = L, cf = CFrame.new(P + UP * 0.06) * ROT })
		local tufts = {}
		for i = 1, NT + 1 do
			local o = Vector3.new(0, 0, 0)
			if i <= NT then
				local an = i * math.pi * 2 / NT
				o = Vector3.new(math.cos(an), 0, math.sin(an)) * RT
			end
			tufts[i] = {
				at = S.ground(P + o),
				root = (i <= NT) and S.part({ size = Vector3.new(0.18, 0.12, 1), color = cL, transp = 1, life = L }) or nil,
				leaf = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = (i % 2 == 0) and LEAF2 or cL, mat = "Grass", transp = 1, life = L }),
				h = 0,
			}
		end
		-- run = radici che corrono (0..1), lawn = raggio del prato, wig = solletico
		local st = { run = 0, lawn = 0.25, wig = 0 }
		S.loop(function(dt, t)
			if not lawn.Parent then
				return false
			end
			lawn.Size = Vector3.new(0.12, st.lawn * 2, st.lawn * 2)
			for i = 1, NT + 1 do
				local q = tufts[i]
				if q.root and st.run > 0 then
					q.root.Transparency = 0
					rod(q.root, B + UP * 0.1, (B + UP * 0.1):Lerp(q.at + UP * 0.1, st.run), 0.18)
				end
				if q.h > 0.05 then
					local w = math.sin(t * 14 + i) * st.wig
					q.leaf.Transparency = 0
					q.leaf.Size = Vector3.new(1.1 + q.h * 0.15, q.h, 1.1 + q.h * 0.15)
					q.leaf.CFrame = CFrame.new(q.at + UP * (q.h / 2)) * CFrame.Angles(w, 0, -w)
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			local y = 13 * (1 - a * a)
			if pot.Parent then
				pot.CFrame = CFrame.new(B + UP * (0.9 + y)) * ROT
				bush.CFrame = CFrame.new(B + UP * (2.4 + y))
			end
		end, function()
			S.fx("thud", { pos = B, r = 2 })
			S.say(B + UP * 5, "QUI C'E' POSTO!", cL, 0.6)
		end)
		S.seq({
			{ 0.35, function()
				S.warn(P, RT + 0.8, 1.0, c)
				S.anim(0.55, function(a)
					st.run = S.ease.out(a)
					st.lawn = 0.25 + (RT + 0.6) * a
				end)
			end },
			{ 0.9, function()
				S.show("label", P + UP * 6, { tx = "SI ALLARGANO!", c = cL, size = 1 })
				for i = 1, NT + 1 do
					G.after(i * 0.04, function()
						local q = tufts[i]
						S.anim(0.2, function(a)
							q.h = 1.4 * S.ease.back(a)
						end)
					end, "erbe ciuffo")
				end
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				st.wig = 0.35
				S.say(P + UP * 6, "IH IH, SOLLETICO!", LEAF2, 0.6)
				S.hit(u, P, RT + 0.8, 3 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				S.warn(P, RT + 1, 0.75, c)
			end },
			{ 2.2, function()
				st.wig = 0.1
				for i = 1, NT + 1 do
					local q = tufts[i]
					S.anim(0.2, function(a)
						q.h = 1.4 + 4 * S.ease.out(a)
					end)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TUTTO UN ORTO!", c = cL, size = 1.3 })
				S.show("ring", P + UP, { c = LEAF2, r = 6, n = 2 })
				S.show("props", P + UP * 2, { c = cL, c2 = LEAF2, n = 12, mode = "wedge", size = 0.35 })
				S.hit(u, P, RT + 1, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.65, function()
				S.fade(pot, 0.35)
				S.fade(bush, 0.35)
				S.fade(lawn, 0.35)
				for i = 1, NT + 1 do
					S.fade(tufts[i].leaf, 0.35)
					if tufts[i].root then
						S.fade(tufts[i].root, 0.35)
					end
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
			end, "erbe_aromatiche")
		end,
	}
end
