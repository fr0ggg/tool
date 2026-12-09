-- PORTATILE (stella S, build): il portatile che spara finestre pop-up resta. In piu' accanto al nemico
-- piomba un PORTATILE gigante chiuso: si apre, "CIAO!", e prova tutte le sue modalita'. "MODALITA'
-- TABLET!": lo schermo si ribalta fino in fondo e si spiaccica sul nemico (il cerchio e' l'avviso). Poi
-- "MODALITA' TENDA!": si alza a capanna sopra di lui e lo fa dormire. Infine "CHIUDI!": le due meta' si
-- richiudono di scatto, "CLAC!", e lo sparano in aria. Il portatile sbadiglia: "ARRESTO IN CORSO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local SCREEN = Color3.fromRGB(70, 170, 255)
	local KEYS = Color3.fromRGB(40, 42, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or SILVER
			local cS = item.colors[2] or SCREEN
			local c = G.fxColor(item.fx, cS)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = d:Cross(UP).Unit
				local L, W, TH = 8, 9, 0.6
				local LIFE = 3.9
				local base = S.part({ size = Vector3.new(W, TH, L), color = cB, mat = "Metal", life = LIFE })
				local keys = S.part({ size = Vector3.new(W - 1.2, 0.1, L - 2.5), color = KEYS, life = LIFE })
				local lid = S.part({ size = Vector3.new(W, TH, L), color = cB, mat = "Metal", life = LIFE })
				local scr = S.part({ size = Vector3.new(W - 1, 0.1, L - 1), color = cS, neon = true, transp = 1, life = LIFE })
				-- mode "open": cerniera a terra, lo schermo gira di th; mode "tent": cerniera alzata, angolo ph
				local st = { mode = "open", th = 0, ph = 0, drop = 14 }
				local function slab(p, H, dv, nv, extra)
					local cen = H + dv * (L / 2) + nv * extra
					p.CFrame = CFrame.fromMatrix(cen, sd, (-dv):Cross(sd))
				end
				S.loop(function()
					if not base.Parent then
						return false
					end
					local H, bd, ld, bn, ln
					if st.mode == "open" then
						H = P + UP * (TH / 2 + st.drop)
						local a = math.rad(st.th)
						bd = -d
						bn = UP
						ld = -d * math.cos(a) + UP * math.sin(a)
						ln = -UP * math.cos(a) - d * math.sin(a)
					else
						local a = math.rad(st.ph)
						H = P + UP * (TH / 2 + L * math.sin(a))
						bd = -d * math.cos(a) - UP * math.sin(a)
						bn = UP * math.cos(a) - d * math.sin(a)
						ld = d * math.cos(a) - UP * math.sin(a)
						ln = UP * math.cos(a) + d * math.sin(a)
					end
					slab(base, H, bd, bn, 0)
					slab(keys, H + bd * 0.4, bd, bn, TH / 2 + 0.05)
					local lift = (st.mode == "open") and (TH * (1 - math.min(st.th, 30) / 30)) or 0
					slab(lid, H + bn * lift, ld, ln, 0)
					slab(scr, H + bn * lift, ld, ln, TH / 2 + 0.06)
					return S.alive(rec)
				end, LIFE)
				-- arriva dal cielo, chiuso
				S.anim(0.3, function(a)
					st.drop = 14 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P - d * 4, r = 4 })
				end)
				S.seq({
					{ 0.35, function()
						S.anim(0.4, function(a)
							st.th = 100 * S.ease.back(a)
						end)
						scr.Transparency = 0
						S.say(scr, "CIAO!", cS, 0.7)
						S.show("screen", P - d * 2 + UP * 6, { tx = "MODALITA_TABLET_TENDA", c = cS })
					end },
					{ 0.85, function()
						S.say(P + UP * 10, "MODALITA' TABLET!", cS, 0.8)
						S.warn(P + d * (L / 2), 5.5, 0.75, c)
					end },
					{ 1.6, function()
						S.anim(0.15, function(a)
							st.th = 100 + 80 * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + d * 4 + UP * 4, { tx = "SPLAT!", c = cS, size = 1.2 })
							S.fx("thud", { pos = P + d * 4, r = 5 })
							S.hit(u, P + d * (L / 2), 5.5, 7 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.05, function()
						st.mode = "tent"
						st.ph = 0
						S.say(P + UP * 11, "MODALITA' TENDA!", cB, 0.8)
						S.anim(0.4, function(a)
							st.ph = 55 * S.ease.out(a)
						end)
						S.warn(P, 4.5, 0.9, c)
						G.after(0.35, function()
							if e and e.alive and S.alive(rec) then
								S.status(e, "slow", 1, 0.5, u)
								S.show("glyphs", P + UP * 3, { tx = "ZZZ", c = cS, n = 5 })
							end
						end, "portatile tenda")
					end },
					{ 2.95, function()
						S.say(P + UP * 12, "CHIUDI!", cS, 0.6)
						S.anim(0.12, function(a)
							st.ph = 55 + 35 * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "CLAC!", c = cB, size = 1.4 })
							S.shake(P, 0.7)
							S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 16, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.35, function()
						S.say(lid, "ARRESTO IN CORSO...", cS, 0.7)
						scr.Transparency = 1
					end },
					{ 3.6, function()
						for _, p in ipairs({ base, keys, lid, scr }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "computer_portatile")
		end,
	}
end
