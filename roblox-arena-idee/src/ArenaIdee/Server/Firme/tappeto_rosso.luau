-- TAPPETO ROSSO (stella P, strike): srotoli il tappeto rosso a tutta velocita' e travolgi chi c'e' sopra,
-- come sempre. Poi resta steso fino al nemico e in fondo si alza il pannello delle foto con le stelline.
-- "BENVENUTA STAR!": qualcuno scuote il tappeto dal tuo lato e un'ONDA DI VELLUTO corre lungo la passerella
-- (il cerchio avvisa dove arriva): "FLAP!" e lui fa un saltello, "FLAP!" uno piu' alto, e la terza onda,
-- enorme, "FLAAAP!", lo sbalza contro il pannello tra i flash: "CHE ENTRATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 25, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local O = S.ground(G.pos(u) + d * 2)
				local xP = math.max(4, (P - O).Magnitude)
				local Lc = xP + 4
				local seg = Lc / N
				local L = 4
				local parts = {}
				for i = 1, N do
					parts[i] = S.part({ size = Vector3.new(3.2, 0.2, seg + 0.05), color = cR, mat = "Fabric", life = L })
				end
				local wall = S.part({ size = Vector3.new(7, 5, 0.3), color = Color3.fromRGB(25, 20, 40), life = L })
				local trim = S.part({ size = Vector3.new(7.2, 0.4, 0.4), color = cG, mat = "Metal", life = L })
				local st = { x = -10, amp = 0, rise = -5.5 }
				S.loop(function()
					if not wall.Parent then
						return false
					end
					for i = 1, N do
						local xi = (i - 0.5) * seg
						local g = (xi - st.x) / 1.6
						local h = st.amp * math.exp(-g * g)
						parts[i].CFrame = S.face(O + d * xi + UP * (0.1 + h), d)
					end
					local W = O + d * (Lc + 0.5) + UP * (2.5 + st.rise)
					wall.CFrame = S.face(W, d)
					trim.CFrame = S.face(W + UP * 2.6, d)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.rise = -5.5 * (1 - S.ease.back(a))
				end)
				S.say(wall, "BENVENUTA STAR!", cG, 1)
				S.show("sparkle", O + d * Lc + UP * 3, { c = cG, n = 10 })
				-- tre onde lungo la passerella, sempre piu' alte
				local waves = { { 0.45, 1, "FLAP!", 3, 10, 0 }, { 1.25, 1.6, "FLAP!", 3, 14, 0 }, { 2.05, 2.6, "FLAAAP!", 7, 18, 26 } }
				local travel = 0.8
				local ta = travel * xP / Lc
				for j = 1, 3 do
					local wv = waves[j]
					G.after(math.max(0, wv[1] + ta - 0.6), function()
						if S.alive(rec) and u.alive then
							S.warn(P, 3.2, 0.6, c)
						end
					end, "tappeto avviso")
					G.after(wv[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.amp = wv[2]
						S.anim(travel, function(a)
							st.x = -1 + (Lc + 2) * a
						end)
					end, "tappeto onda")
					G.after(wv[1] + ta, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (5 + j * 0.6), { tx = wv[3], c = cR, size = 0.8 + j * 0.2 })
						S.show("smoke", P, { c = cR:Lerp(Color3.new(1, 1, 1), 0.5), n = 3 })
						S.hit(u, P - d * 0.8, 3.2, wv[4] * k, { knock = wv[6], up = wv[5], fx = item.fx, bag = rec })
					end, "tappeto colpo")
				end
				G.after(2.25 + ta, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local W = O + d * (Lc + 0.2) + UP * 3
					S.show("flash", W, { c = Color3.fromRGB(255, 255, 255), r = 10 })
					S.show("sparkle", W, { c = Color3.fromRGB(255, 255, 255), n = 14 })
					S.show("label", W + UP * 4, { tx = "CHE ENTRATA!", c = cG, size = 1.2 })
				end, "tappeto flash")
				G.after(3.4, function()
					for i = 1, N do
						S.fade(parts[i], 0.4)
					end
					S.fade(wall, 0.4)
					S.fade(trim, 0.4)
				end, "tappeto fine")
			end, "tappeto_rosso")
		end,
	}
end
