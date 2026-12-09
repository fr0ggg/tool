-- CANNELLA (stella K, shoot): le cerbottanate di cannella che fanno girare la testa restano. Al primo colpo
-- e poi ogni quattro, sopra il nemico si appende uno SCACCIAPENSIERI di stecche di cannella legate a un
-- cerchietto: dondola nel vento profumato, "DIN... DON..." (il cerchio a terra avvisa) e a ogni rintocco la
-- testa gira un po' di piu'. Poi il filo si spezza, "TIC!", e le stecche piovono tutte insieme: "TOC TOC TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TWINE = Color3.fromRGB(235, 220, 180)
	local N = 6

	local function chimes(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(165, 85, 45)
		local cB = item.colors[2] or Color3.fromRGB(120, 70, 40)
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 150, 80))
		local P = S.ground(G.pos(e))
		local C = P + UP * 11
		local L = 3.2
		local hoop = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.6, 3.6), color = cR, life = L })
		local cord = S.part({ size = Vector3.new(0.12, 4, 0.12), color = TWINE, life = L })
		local sticks = {}
		for i = 1, N do
			local len = 2.6 + (i % 3) * 0.9
			sticks[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(len, 0.5, 0.5), color = (i % 2 == 0) and cB or cR, mat = "Wood", life = L }), len = len }
		end
		-- sway = quanto dondolano, fall = 0..1 caduta, snap = il filo e' spezzato
		local st = { sway = 0.2, fall = 0, snap = false }
		S.loop(function(dt, t)
			if not hoop.Parent then
				return false
			end
			local top = C + UP * math.sin(t * 2) * 0.25
			hoop.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			if not st.snap then
				cord.CFrame = CFrame.new(top + UP * 2)
			end
			for i = 1, N do
				local s = sticks[i]
				local a = i * math.pi * 2 / N
				local off = Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5
				local sx = math.sin(t * 3.1 + i) * st.sway
				local sz = math.cos(t * 2.7 + i * 1.7) * st.sway
				local hang = CFrame.new(top + off) * CFrame.Angles(sx, 0, sz) * CFrame.new(0, -s.len / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				if st.fall > 0 then
					local lie = CFrame.new(P + off * 1.6 + UP * 0.3) * CFrame.Angles(0, a + 0.6, 0)
					s.p.CFrame = hang:Lerp(lie, st.fall)
				else
					s.p.CFrame = hang
				end
			end
			return t < L - 0.05
		end, L)
		S.say(C + UP * 3, "PROFUMO DI CANNELLA!", cR, 0.9)
		S.warn(P, 4.5, 1.6, c)
		local function chime(txt, sway, dmg)
			st.sway = sway
			S.say(sticks[(#txt % N) + 1].p, txt, TWINE, 0.5)
			S.show("ring", C, { c = c, r = 4, n = 1, dur = 0.4 })
			if dmg > 0 and u.alive then
				S.show("glyphs", P + UP * 4, { tx = "@", c = c, n = 4, mode = "swirl", dur = 0.5 })
				S.hit(u, P, 4.5, dmg, { knock = 0, fx = item.fx, bag = w })
			end
		end
		S.seq({
			{ 0.4, function()
				chime("DIN...", 0.45, 0)
			end },
			{ 0.9, function()
				chime("DON...", 0.7, 2 * k)
			end },
			{ 1.4, function()
				chime("DAN!", 1, 2 * k)
				S.warn(P, 4.5, 0.75, cR)
			end },
			{ 1.9, function()
				st.snap = true
				S.say(cord, "TIC!", TWINE, 0.4)
				S.fade(cord, 0.2)
				S.anim(0.3, function(a)
					st.fall = a * a
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC TOC TOC!", c = cR, size = 1.2 })
				S.show("smoke", P + UP, { c = cB, n = 6 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4.5, 7 * k, { knock = 16, up = 8, stun = 0.5, fx = item.fx, bag = w })
			end },
			{ 2.75, function()
				S.fade(hoop, 0.35)
				for i = 1, N do
					S.fade(sticks[i].p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.15, function()
				chimes(ps, item, w)
			end, "cannella")
		end,
	}
end
