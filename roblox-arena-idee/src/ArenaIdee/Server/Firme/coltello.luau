-- COLTELLO (stella D, arma): i colpi normali restano. Al primo colpo e poi ogni 8, "CHI HA FAME?": davanti
-- a te spunta una pagnotta gigante e il coltello spalma una lunga PISTA DI BURRO lucido verso la mira (e'
-- anche l'avviso). Dalla pagnotta saltano fuori tre fette che atterrano piatte sulla pista e partono come
-- SLITTINI, una dopo l'altra, "WHEEE!", scivolando sul burro sempre piu' veloci addosso a chi c'e' in fondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRUST = Color3.fromRGB(200, 140, 70)
	local CRUMB = Color3.fromRGB(250, 230, 185)
	local BUTTER = Color3.fromRGB(255, 230, 110)

	local function sleds(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c = G.fxColor(item.fx, BUTTER)
		local dir = S.dir(u, ps.aim)
		local start = S.ground(G.pos(u) + dir * 3)
		local len = 24 * sz
		local L = 3.2
		S.say(u.model, "CHI HA FAME?", BUTTER, 1)
		local butter = S.part({ size = Vector3.new(4.5, 0.12, len), cf = S.face(start + dir * (len / 2) + UP * 0.07, dir), color = c, transp = 0.15, mat = "Glass", life = L })
		S.fade(butter, L - 0.1)
		for i = 1, 3 do
			S.warn(start + dir * (len * i / 3.4), 2.8, 1.1, c)
		end
		local loaf = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.6, 4.4) * sz, color = CRUST, life = 2.2, cf = S.face(start - dir * 1.5 + UP * 1.3, dir) })
		S.show("label", start + UP * 4, { tx = "SPALMA SPALMA!", c = BUTTER, size = 0.8 })
		for i = 1, 3 do
			local sl = S.part({ size = Vector3.new(3 * sz, 0.5, 3.2 * sz), color = CRUMB, life = L })
			local cr = S.part({ size = Vector3.new(3.3 * sz, 0.35, 3.5 * sz), color = CRUST, life = L })
			local spot = start + dir * 1.5
			local st = { p = loaf.Position, ang = 0 }
			local function put()
				local cf = S.face(st.p, dir) * CFrame.Angles(st.ang, 0, 0)
				if sl.Parent then
					sl.CFrame = cf
					cr.CFrame = cf * CFrame.new(0, -0.35, 0)
				end
			end
			put()
			S.seq({
				-- salta fuori dalla pagnotta e atterra piatta sulla pista
				{ 0.15 + (i - 1) * 0.2, function()
					S.show("label", loaf.Position + UP * 2.5, { tx = "ZAC!", c = CRUMB, size = 0.6 })
					local from = st.p
					S.anim(0.3, function(a)
						st.p = from:Lerp(spot + UP * 0.5, a) + UP * math.sin(a * math.pi) * 3
						st.ang = (1 - a) * 1.4
						put()
					end)
				end },
				-- parte lo slittino
				{ 1.15 + (i - 1) * 0.3, function()
					if not u.alive then
						return
					end
					local last = i == 3
					if i == 1 then
						S.say(u.model, "WHEEE!", BUTTER, 0.6)
					end
					local seen = {}
					local a0 = spot + UP * 0.5
					local b0 = start + dir * len + UP * 0.5
					local prev = a0 + UP * 1.5
					S.anim(0.55, function(a)
						st.p = a0:Lerp(b0, a * a)
						put()
						local now = st.p + UP * 1.5
						S.sweep(u, prev, now, 2.4, (last and 6 or 3) * k, { knock = last and 22 or 12, up = last and 8 or 3, fx = item.fx, bag = w }, seen)
						prev = now
					end, function()
						if last then
							S.show("label", b0 + UP * 4, { tx = "SLITTA DI PANE!", c = CRUST, size = 1.2 })
						end
						S.fx("poof", { pos = b0, r = 2, c = CRUMB })
						S.fade(sl, 0.3)
						S.fade(cr, 0.3)
					end)
				end },
			})
		end
		G.after(1.1, function()
			S.fade(loaf, 0.4)
		end, "coltello pagnotta")
		item.ready = G.now() + 2
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 then
				return false
			end
			return sleds(ps, item, w)
		end,
	}
end
