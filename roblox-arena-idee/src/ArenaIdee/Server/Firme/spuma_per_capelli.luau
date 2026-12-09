-- SPUMA PER CAPELLI (stella Q, bomb): la bomboletta che si attacca e scoppia in una montagna di schiuma
-- resta. In piu' sotto il nemico la spuma non smette piu' di uscire (il cerchio e' l'avviso): "PLOF!" una
-- nuvola bianca lo solleva, "PLOF!" un'altra sopra, "PLOF!" una terza, e lui si ritrova in cima a una TORRE
-- DI SPUMA soffice e traballante. "TROPPA SPUMA!": la torre ondeggia sempre di piu' e crolla in una pozza
-- spumosa, "SPLOFF!", che lascia chi c'e' dentro lento e impiastricciato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(250, 252, 255)
	local SKY = Color3.fromRGB(160, 215, 255)
	local LV = { { 4.6, 2 }, { 4, 5.4 }, { 3.4, 8.4 } }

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cF = item.colors[1] or FOAM
				local cS = item.colors[2] or SKY
				local c = G.fxColor(item.fx, cS)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.6
				local blobs, fluff = {}, {}
				for i = 1, 3 do
					blobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cF, mat = "Sand", life = L })
					fluff[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cS, mat = "Sand", life = L })
				end
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = cF, mat = "Sand", transp = 1, life = L })
				local st = { g = { 0, 0, 0 }, sway = 0, fall = 0 }
				S.loop(function(dt, t)
					if not pool.Parent then
						return false
					end
					for i = 1, 3 do
						local s = LV[i][1] * st.g[i] * (1 - st.fall)
						local off = math.sin(t * 7) * st.sway * i * 0.6
						local p = P + UP * (LV[i][2] * (1 - st.fall) + 0.5) + Vector3.new(off, 0, off * 0.5)
						blobs[i].Size = Vector3.new(1, 1, 1) * math.max(0.2, s)
						blobs[i].CFrame = CFrame.new(p)
						fluff[i].Size = Vector3.new(1, 1, 1) * math.max(0.2, s * 0.55)
						fluff[i].CFrame = CFrame.new(p + Vector3.new(math.cos(i * 2), 0.6, math.sin(i * 2)) * s * 0.45)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.2, 1.35, c)
				S.say(P + UP * 5, "SPUMA... ANCORA SPUMA...", cS, 0.6)
				for i = 1, 3 do
					S.seq({
						{ 0.6 + (i - 1) * 0.35, function()
							S.anim(0.2, function(a)
								st.g[i] = S.ease.back(a)
							end)
							S.show("label", P + UP * (LV[i][2] + 3), { tx = "PLOF!", c = cS, size = 0.6 + i * 0.15 })
							if u.alive and S.alive(rec) then
								S.hit(u, P, 3.2, 2 * k, { knock = 0, up = 10 + i * 3, fx = item.fx, bag = rec })
							end
						end },
					})
				end
				S.seq({
					{ 1.5, function()
						S.say(P + UP * 12, "TROPPA SPUMA!", cS, 0.7)
						S.warn(P, 6, 0.75, c)
						S.anim(0.7, function(a)
							st.sway = 1.4 * a
						end)
					end },
					{ 2.25, function()
						S.anim(0.2, function(a)
							st.fall = a
						end)
						pool.Transparency = 0.1
						S.anim(0.25, function(a)
							local r = 2 + 10 * S.ease.out(a)
							pool.Size = Vector3.new(0.5, r, r)
							pool.CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
						end)
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLOFF!", c = cF, size = 1.4 })
						S.show("smoke", P + UP * 1, { c = cF, n = 8 })
						S.hit(u, P, 6, 8 * k, { knock = 10, slow = 2.5, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.fade(pool, 0.35)
						for i = 1, 3 do
							S.fade(blobs[i], 0.3)
							S.fade(fluff[i], 0.3)
						end
					end },
				})
			end, "spuma_per_capelli")
		end,
	}
end
