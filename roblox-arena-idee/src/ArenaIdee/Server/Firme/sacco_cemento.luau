-- SACCO DI CEMENTO (stella T, throw): il sacco che si sfonda in una nuvola grigia resta. In piu' accanto
-- al nemico atterra un SACCO vuoto gigante con scritto "25 KG": scivola sotto di lui e gli sale fino alla
-- vita: "CORSA NEI SACCHI!". "PRONTI... VIA!": il sacco lo costringe a fare tre saltelli, "HOP! HOP!
-- HOP!", sempre piu' alti (il cerchio d'avviso lo segue). Al quarto inciampa: "PATAPUNF!", il sacco si
-- affloscia e sbuffa una nuvola di polvere grigia che lo lascia rallentato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(215, 205, 180)
	local GREY = Color3.fromRGB(165, 165, 170)
	local BAND = Color3.fromRGB(200, 70, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[2] or PAPER
				local cG = item.colors[1] or GREY
				local c = G.fxColor(item.fx, Color3.fromRGB(120, 120, 130))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local sack = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.4, 4.4), color = cP, mat = "Fabric", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.55, 4.55), color = BAND, mat = "Fabric", life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.7, 4.7), color = cP:Lerp(Color3.new(0, 0, 0), 0.15), mat = "Fabric", life = L })
				-- h = altezza del sacco, hop = salto, at = dove sta (segue il nemico quando lo veste)
				local st = { h = 0.6, hop = 0, at = P + side * 3, follow = false }
				local function where()
					if st.follow and e and e.alive then
						return S.ground(G.pos(e))
					end
					return st.at
				end
				S.loop(function()
					if not sack.Parent then
						return false
					end
					local B = where() + UP * st.hop
					local rot = CFrame.Angles(0, 0, math.pi / 2)
					sack.Size = Vector3.new(st.h, 4.4, 4.4)
					sack.CFrame = CFrame.new(B + UP * (st.h / 2)) * rot
					band.CFrame = CFrame.new(B + UP * (st.h * 0.5)) * rot
					rim.CFrame = CFrame.new(B + UP * st.h) * rot
					return S.alive(rec)
				end, L)
				local A0 = S.ground(G.pos(u)) + d * 3 + UP * 2
				S.anim(0.4, function(a)
					st.at = A0:Lerp(P + side * 3, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					st.at = P + side * 3
					S.fx("thud", { pos = st.at, r = 2 })
					S.say(sack, "25 KG", BAND, 0.6)
				end)
				local function hop(n)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = where()
					S.show("label", Q + UP * 6, { tx = "HOP!", c = cP, size = 0.8 + n * 0.15 })
					S.anim(0.4, function(a)
						st.hop = (1.5 + n) * 4 * a * (1 - a)
					end)
					S.hit(u, Q, 3, 3 * k, { knock = 4, up = 10 + 5 * n, bag = rec })
				end
				S.seq({
					{ 0.5, function()
						st.follow = true
						S.anim(0.3, function(a)
							st.h = 0.6 + 2.6 * S.ease.back(a)
						end)
						S.say(P + UP * 7, "CORSA NEI SACCHI!", cP, 0.8)
						S.warn(where(), 3, 0.9, c)
					end },
					{ 0.85, function()
						S.show("label", P + UP * 5, { tx = "PRONTI... VIA!", c = cG, size = 1 })
					end },
					{ 1.4, function()
						hop(1)
						S.warn(where(), 3, 0.5, c)
					end },
					{ 1.9, function()
						hop(2)
						S.warn(where(), 3, 0.5, c)
					end },
					{ 2.4, function()
						hop(3)
						S.warn(where(), 4, 0.6, c)
					end },
					{ 3.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = where()
						S.show("label", Q + UP * 6, { tx = "PATAPUNF!", c = cG, size = 1.3 })
						S.show("smoke", Q + UP, { c = cG, c2 = cP, n = 12, r = 5 })
						S.hit(u, Q, 4, 6 * k, { knock = 10, slow = 2, fx = item.fx, bag = rec })
						local h0 = st.h
						S.anim(0.25, function(a)
							st.h = h0 - (h0 - 0.4) * a
						end)
					end },
					{ 3.3, function()
						S.fade(sack, 0.25)
						S.fade(band, 0.25)
						S.fade(rim, 0.25)
					end },
				})
			end, "sacco cemento")
		end,
	}
end
