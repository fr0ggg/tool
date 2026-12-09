-- TELO MARE (stella P, trap): il telo dove si scivola come su un sapone resta. In piu' sotto il nemico si
-- stende un telo gigante a righe (e' l'avviso) e qualcuno lo prende per i due capi per SBATTERE VIA LA
-- SABBIA: "FLAP!", "FLAP!", due onde corrono lungo il telo e lo fanno saltellare. Poi l'ultima sbattuta,
-- "SCIACK!": un'onda enorme lo lancia in aria in una nuvola di sabbia. "ECCO, ORA E' PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 205, 150)
	local N = 9
	local LEN = 13

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(40, 200, 200), item.colors[2] or Color3.fromRGB(250, 210, 60), item.colors[3] or Color3.new(1, 1, 1) }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local strips = {}
				for i = 1, N do
					strips[i] = S.part({ size = Vector3.new(7, 0.2, LEN / N + 0.1), color = cols[1 + (i - 1) % 3], mat = "Fabric", life = L })
				end
				-- onda: x = posizione della cresta lungo il telo (0..1), amp = altezza; open = quanto e' steso
				local st = { x = -1, amp = 0, open = 0 }
				local A = P - d * (LEN / 2)
				S.loop(function(dt, t)
					if not strips[1].Parent then
						return false
					end
					for i = 1, N do
						local f = (i - 0.5) / N
						local y = st.amp * math.exp(-((f - st.x) * 4) ^ 2)
						local z = (f - 0.5) * LEN * st.open
						local slope = -st.amp * 8 * (f - st.x) * 4 * math.exp(-((f - st.x) * 4) ^ 2) / LEN
						strips[i].CFrame = S.face(P + d * z + UP * (0.12 + y), d) * CFrame.Angles(math.atan(slope), 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.open = S.ease.out(a)
				end)
				S.say(P + UP * 4, "VIA LA SABBIA!", cols[2], 0.7)
				S.warn(P, 4.5, 0.9, c)
				-- una sbattuta: l'onda parte dal capo vicino a te e corre fino all'altro
				local function flap(t0, amp, word, dmg, up, last)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(A + UP * 3, word, cols[3], 0.5)
						S.anim(0.55, function(a)
							st.x = -0.1 + a * 1.2
							st.amp = amp * math.sin(a * math.pi) + 0.01
						end, function()
							st.amp = 0
						end)
						G.after(0.27, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (4 + amp), { tx = word, c = cols[2], size = last and 1.4 or 0.9 })
							S.show("smoke", P, { c = SAND, n = last and 8 or 3 })
							S.hit(u, P, 4.5, dmg * k, { knock = last and 18 or 0, up = up, stun = (not last) and 0.3 or nil, fx = item.fx, bag = rec })
							if not last then
								S.warn(P, 4.5, 0.55, c)
							end
						end, "telo onda")
					end, "telo flap")
				end
				flap(0.65, 2, "FLAP!", 3, 10, false)
				flap(1.25, 2.6, "FLAP!", 3, 12, false)
				flap(1.95, 5, "SCIACK!", 8, 26, true)
				S.seq({
					{ 2.85, function()
						S.say(P + UP * 3, "ECCO, ORA E' PULITO!", cols[1], 0.7)
						S.anim(0.4, function(a)
							st.open = 1 - a * 0.9
						end)
					end },
					{ 3.2, function()
						for i = 1, N do
							S.fade(strips[i], 0.3)
						end
					end },
				})
			end, "telo_mare")
		end,
	}
end
