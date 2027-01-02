-- RESPINGERE (stella T, force): la spinta invisibile che scaraventa via tutti resta. Al primo colpo e poi
-- ogni tre si scopre finalmente CHI spinge: nessuno! Solo due guanti bianchi che galleggiano nell'aria e una
-- fila di impronte che compaiono da sole sul prato, passo dopo passo, fino al nemico (sono l'avviso). I
-- guanti si sfregano, "PERMESSO...", danno una spintarella, "OPLA'!", poi prendono la rincorsa all'indietro
-- ("UNO... DUE...") e "VIA DI QUI!": lo spintone a due mani che lo fa volare lontano. Poi salutano: "CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local PRINT = Color3.fromRGB(120, 200, 255)
	local NP = 6

	local function ghost(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.reT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[2] or GLOVE
		local c = G.fxColor(item.fx, item.colors[1] or PRINT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local S0 = S.ground(G.pos(u) + d * 2)
		local T = P - d * 3.2
		local L = 3.2
		local hands = {}
		for i = 1, 2 do
			hands[i] = {
				palm = S.part({ size = Vector3.new(1.4, 1.6, 0.6), color = cG, life = L }),
				thumb = S.part({ size = Vector3.new(0.4, 0.9, 0.4), color = cG, life = L }),
				cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.5, 1.5), color = cG, life = L }),
			}
		end
		local prints = {}
		for i = 1, NP do
			prints[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.08, 1.1, 1.6), color = c, neon = true, transp = 1, life = L })
		end
		-- q: dove sta "lui", l'invisibile; jab: mani in avanti; rub: le mani si sfregano
		local st = { q = S0, jab = 0, rub = 0 }
		S.loop(function(dt, t)
			if not hands[1].palm.Parent then
				return false
			end
			for i = 1, 2 do
				local sx = (i == 1) and 1 or -1
				local h = st.q + side * (sx * (1.3 - st.rub * 0.8 + math.sin(t * 20) * 0.3 * st.rub)) + UP * (4 + math.sin(t * 3 + i) * 0.2) + d * st.jab
				local F = S.face(h, d)
				local m = hands[i]
				m.palm.CFrame = F
				m.thumb.CFrame = F * CFrame.new(-0.8 * sx, -0.1, 0) * CFrame.Angles(0, 0, sx * 0.5)
				m.cuff.CFrame = F * CFrame.new(0, 0, 0.6) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return u.alive
		end, L)
		-- i passi dell'invisibile: impronte una dopo l'altra fino al nemico
		for i = 1, NP do
			G.after(0.12 * i, function()
				local f = i / NP
				local sx = (i % 2 == 0) and 1 or -1
				local p = S0:Lerp(T, f) + side * (sx * 0.7) + UP * 0.06
				prints[i].Transparency = 0.2
				prints[i].CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, math.pi / 2)
				st.q = S0:Lerp(T, f)
			end, "respingere")
		end
		S.warn(P, 3.6, 1.0, c)
		local function push(r, dmg, opts, reach)
			S.anim(0.12, function(a)
				st.jab = reach * a
			end, function()
				S.anim(0.25, function(a)
					st.jab = reach * (1 - a)
				end)
			end)
			opts.fx = item.fx
			opts.bag = bag
			return S.hit(u, P + d * 1.5, r, dmg * k, opts)
		end
		S.seq({
			{ 0.8, function()
				S.say(hands[1].palm, "PERMESSO...", c, 0.5)
				S.anim(0.4, function(a)
					st.rub = math.sin(a * math.pi)
				end)
			end },
			{ 1.25, function()
				if u.alive then
					S.show("label", P + UP * 6, { tx = "OPLA'!", c = c, size = 0.9 })
					push(3.6, 3, { knock = 10 }, 2)
				end
			end },
			{ 1.45, function()
				S.say(hands[2].palm, "UNO... DUE...", c, 0.7)
				local q0 = st.q
				S.anim(0.6, function(a)
					st.q = q0 - d * 3 * S.ease.out(a)
				end)
				S.warn(P + d * 1.5, 4.6, 0.8, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				local q0 = st.q
				S.anim(0.15, function(a)
					st.q = q0 + d * 5 * a
				end)
				S.show("label", P + UP * 7, { tx = "VIA DI QUI!", c = c, size = 1.3 })
				S.fx("force", { c = c, mode = "repel", pos = P, r = 5, time = 0.4 })
				push(4.6, 8, { knock = 40, up = 10, stun = 0.3 }, 3)
			end },
			{ 2.7, function()
				S.say(hands[1].palm, "CIAO!", cG, 0.5)
				for i = 1, 2 do
					S.fade(hands[i].palm, 0.4)
					S.fade(hands[i].thumb, 0.4)
					S.fade(hands[i].cuff, 0.4)
				end
				for i = 1, NP do
					S.fade(prints[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.reT or 0) then
				return
			end
			G.after(0.15, function()
				ghost(ps, item, w)
			end, "respingere")
		end,
	}
end
