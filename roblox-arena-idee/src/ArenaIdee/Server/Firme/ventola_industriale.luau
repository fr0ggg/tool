-- VENTOLA INDUSTRIALE (stella S, force): la pala enorme che soffia i nemici fino al muro resta. Al primo
-- uso e poi ogni tre il nemico finisce nella GALLERIA DEL VENTO: tre archi di lamiera a strisce gialle e nere
-- spuntano in fila attorno a lui, accanto si accende un cartello "PROVA AERODINAMICA" e tra gli archi corrono
-- le righe bianche del vento (i cerchi sulla corsia sono l'avviso). Il cartello sale, "VENTO 20... 60...
-- 120!", e lui slitta indietro arco dopo arco, finche' "BOCCIATO!": esce dalla galleria come un tappo, "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 205, 40)
	local DARK = Color3.fromRGB(45, 45, 50)
	local AIR = Color3.fromRGB(235, 245, 255)
	local NL = 6

	local function tunnel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.galleriaT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[2] or YEL
		local cD = item.colors[1] or DARK
		local c = G.fxColor(item.fx, AIR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local arches = {}
		for i = 1, 3 do
			local col = (i % 2 == 0) and cD or cY
			arches[i] = {
				S.part({ size = Vector3.new(0.8, 7, 0.8), color = col, mat = "Metal", life = L }),
				S.part({ size = Vector3.new(0.8, 7, 0.8), color = col, mat = "Metal", life = L }),
				S.part({ size = Vector3.new(8.4, 0.8, 0.8), color = (i % 2 == 0) and cY or cD, mat = "Metal", life = L }),
			}
		end
		local lines = {}
		for i = 1, NL do
			lines[i] = S.part({ size = Vector3.new(0.15, 0.15, 3), color = AIR, neon = true, transp = 0.3, life = L })
		end
		local sign = S.part({ size = Vector3.new(0.3, 2, 4), color = cY, life = L, cf = S.face(S.ground(P - d * 4 + side * 6) + UP * 4, side) })
		local S0 = P - d * 5
		local st = { y = -7.5, v = 10 }
		S.loop(function(dt, t)
			if not (lines[1].Parent and u.alive) then
				return false
			end
			for i = 1, 3 do
				local C = P + d * ((i - 1) * 5 - 2)
				local cf = S.face(C, d)
				arches[i][1].CFrame = cf * CFrame.new(-4, st.y + 3.5, 0)
				arches[i][2].CFrame = cf * CFrame.new(4, st.y + 3.5, 0)
				arches[i][3].CFrame = cf * CFrame.new(0, st.y + 7, 0)
			end
			for i = 1, NL do
				local s = ((t * st.v + i * 3.1) % 18)
				local off = side * (((i * 1.7) % 6) - 3) + UP * (1 + (i * 1.3) % 4.5)
				lines[i].CFrame = S.face(S0 + d * s + off, d)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = -7.5 * (1 - S.ease.back(a))
		end)
		S.say(sign, "PROVA AERODINAMICA", cY, 0.8)
		S.warn(P, 4, 1.0, c)
		local function tPos()
			local t2 = e.alive and G.pos(e)
			if t2 and (t2 - P):Dot(d) > -4 and (t2 - P):Dot(d) < 14 then
				return S.ground(t2)
			end
			return nil
		end
		local steps = { { 0.5, "VENTO 20", 0 }, { 1.0, "VENTO 60", 2 }, { 1.45, "VENTO 120!", 3 } }
		for n = 1, 3 do
			local sp = steps[n]
			G.after(sp[1], function()
				if not u.alive then
					return
				end
				st.v = 10 + n * 12
				S.show("label", sign.Position + UP * (2 + n * 0.5), { tx = sp[2], c = cY, size = 0.9 + n * 0.15 })
				local T = tPos()
				if sp[3] > 0 and T then
					S.hit(u, T - d * 3, 4.5, sp[3] * k, { knock = 14 + n * 4, stun = 0.3, fx = item.fx, bag = bag })
				end
			end, "ventola_industriale vento")
		end
		S.seq({
			{ 0.8, function()
				S.warn(S.ground(P + d * 5), 4, 1.3, c)
			end },
			{ 1.4, function()
				S.warn(S.ground(P + d * 10), 4, 1.0, c)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.say(sign, "BOCCIATO!", Color3.fromRGB(230, 60, 50), 0.8)
				local T = tPos()
				if T then
					S.show("label", T + UP * 6, { tx = "POP!", c = AIR, size = 1.4 })
					S.show("smoke", T, { c = AIR, n = 5 })
					S.hit(u, T - d * 3, 5, 8 * k, { knock = 50, up = 10, fx = item.fx, bag = bag })
				end
			end },
			{ 2.65, function()
				S.anim(0.35, function(a)
					st.y = -7.5 * a
				end)
				S.fade(sign, 0.35)
				for i = 1, NL do
					S.fade(lines[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.galleriaT or 0) then
				return
			end
			tunnel(ps, item, w)
		end,
	}
end
