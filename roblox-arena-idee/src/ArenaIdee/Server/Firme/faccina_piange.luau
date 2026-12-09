-- FACCINA CHE PIANGE (stella O, shoot): le fontane di lacrime restano. Al primo colpo e poi ogni quarto una
-- faccina triste gigante ti spunta sopra la testa, "BUAAAH!", e fluttua sopra il nemico. Li' piange cosi'
-- tanto che si riempie delle sue lacrime: si gonfia come un palloncino d'acqua, sempre piu' azzurra e
-- tremolante, "BLOB... BLOB...", gocciolando in testa a chi sta sotto (il cerchio e' l'avviso). Finche'
-- scoppia: "SPLASH!", un'ondata che spinge via tutti. E dalla pozza: "ORA STO MEGLIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 70)
	local WATER = Color3.fromRGB(110, 190, 255)

	local function sob(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, item.colors[2] or WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local ok, face = pcall(S.model, item, { height = 3 })
		if not (ok and face) then
			return
		end
		S.remove(face, 3)
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = c, mat = "Glass", transp = 0.2, life = 3 })
		-- pos = dove sta la faccina, sz = quanto e' gonfia
		local st = { pos = G.pos(u) + UP * 5, sz = 1, wob = 0, dripY = 0 }
		S.loop(function(dt, t)
			if not face.Parent then
				return false
			end
			local wob = math.sin(t * 16) * 0.15 * st.wob
			S.place(face, CFrame.lookAt(st.pos, st.pos - d) * CFrame.Angles(wob, 0, wob * 0.6))
			if drop.Parent then
				st.dripY = (st.dripY + dt * 9) % 6
				drop.CFrame = CFrame.new(st.pos - UP * (1.5 * st.sz + st.dripY))
				drop.Transparency = (st.wob > 0) and 0.2 or 1
			end
			return true
		end, 3)
		S.say(face, "BUAAAH!", c, 0.8)
		local p0 = st.pos
		S.anim(0.5, function(a)
			st.pos = p0:Lerp(P + UP * 7, S.ease.inOut(a)) + UP * (2 * 4 * a * (1 - a))
		end)
		local s0 = 1
		pcall(function()
			s0 = face:GetScale()
		end)
		local function scale(s)
			pcall(function()
				face:ScaleTo(s0 * s)
			end)
		end
		S.seq({
			{ 0.55, function()
				st.wob = 1
				S.warn(P, 4.5, 1.4, c)
				S.say(P + UP * 3, "BLOB... BLOB...", c, 1)
				S.show("tint", face, { c = c, dur = 1.4 })
				S.anim(1.3, function(a)
					st.sz = 1 + a * 0.9
					scale(st.sz)
				end)
			end },
			{ 1.2, function()
				if u.alive then
					S.hit(u, P, 3, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
				end
			end },
			{ 1.95, function()
				S.remove(face)
				S.remove(drop)
				if not u.alive then
					return
				end
				local B = P + UP * 7
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.4 })
				S.show("props", B, { mode = "ball", c = c, c2 = cY, n = 16, size = 0.45 })
				S.fx("geyser", { c = c, pos = P, r = 4.5 })
				S.show("ring", P + UP, { c = c, n = 3, r = 7 })
				S.hit(u, P, 4.5, 9 * k, { knock = 26, slow = 1.5, fx = item.fx, bag = w })
				S.say(P + UP * 1, "ORA STO MEGLIO!", cY, 0.8)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.sobT or 0) then
				return
			end
			w.sobT = G.now() + 4
			G.after(0.1, function()
				sob(ps, item, w)
			end, "faccina_piange")
		end,
	}
end
