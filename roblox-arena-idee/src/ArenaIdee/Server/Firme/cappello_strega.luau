-- CAPPELLO DA STREGA (stella G, arma): le scintille che inseguono restano. Al primo colpo e poi ogni 5 il
-- cappello vola via, sale sopra il nemico e ci gira sopra sempre piu' basso (cerchio verde d'avviso).
-- "ZAC!": gli si cala addosso fino ai piedi e lo chiude dentro. Il cappello trema ("?!"), poi gira come una
-- trottola ("ZIM ZUM ZIM!") e dalla punta lo spara in alto tra le stelline verdi, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 255, 90)
	local PURPLE = Color3.fromRGB(130, 60, 190)

	local function capture(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local e = S.enemy(u, 45)
		if not e then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GREEN)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local hat = S.model(item, { height = 2 })
		S.remove(hat, 2.8)
		local P = S.ground(G.pos(e))
		local h, spin, shake, mode = 9, 0, 0, "hover"
		local caught = {}
		S.say(u.model, "VOLA, CAPPELLO!", PURPLE, 0.7)
		S.fly(hat, G.pos(u) + UP * 4, P + UP * 9, 0.35, 3, function()
			S.loop(function(dt, t)
				if not hat.Parent or mode == "done" then
					return false
				end
				spin = spin + dt * (mode == "top" and 30 or 6)
				local wob = Vector3.new(math.sin(t * 50), 0, 0) * shake
				S.place(hat, CFrame.new(P + UP * h + wob) * CFrame.Angles(0, spin, 0))
				return true
			end, 2.5)
		end)
		S.warn(P, 3.5 * sz, 0.9, c)
		S.anim(0.6, function(a)
			h = 9 - 3 * a
		end)
		G.after(0.95, function()
			if not (u.alive and hat.Parent) then
				return
			end
			S.grow(hat, 1, 2.3 * sz, 0.15)
			S.anim(0.15, function(a)
				h = 6 - 6 * a
			end)
			G.after(0.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZAC!", c = c, size = 1.1 })
				local n, list = S.hit(u, P, 3.5 * sz, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = w })
				for i = 1, #list do
					caught[#caught + 1] = list[i].u
				end
				shake = 0.35
				S.show("glyphs", P + UP * 5, { tx = "?!", c = c, n = 6 })
			end, "cappello cala")
		end, "cappello giu")
		G.after(1.6, function()
			if not hat.Parent then
				return
			end
			shake = 0
			mode = "top"
			S.say(P + UP * 6, "ZIM ZUM ZIM!", c, 0.6)
			S.warn(P, 3.5 * sz, 0.6, PURPLE)
		end, "cappello trottola")
		G.after(2.2, function()
			mode = "done"
			if not (u.alive and hat.Parent) then
				return
			end
			S.fly(hat, P, P + UP * 14, 0.35, 0, function()
				S.fade(hat, 0.3)
			end)
			S.show("sparkle", P + UP * 3, { c = c, n = 14 })
			S.show("label", P + UP * 7, { tx = "PUF!", c = c, size = 1.2 })
			for i = 1, #caught do
				local o = caught[i]
				if o.alive then
					S.hitOne(u, o, 7 * k, { knock = 5, up = 45, fx = item.fx, bag = w })
					S.status(o, "confuse", 2, 1, u)
				end
			end
		end, "cappello spara")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return capture(ps, item, w)
		end,
	}
end
