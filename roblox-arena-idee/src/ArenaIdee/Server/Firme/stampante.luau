-- STAMPANTE (stella J, shoot): i fogli taglienti a raffica restano. Al primo colpo e poi ogni quindici la
-- stampante fa "STAMPA IN CORSO..." e sputa tre FOTOCOPIE del nemico: tre sagome di carta con la sua
-- figura grigia che volano e gli si piantano in piedi attorno (il cerchio e' l'avviso). "COPIA x3!"...
-- poi le copie si accartocciano in palle di carta e gli piombano addosso una dopo l'altra: "CARTA STRACCIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local GREY = Color3.fromRGB(110, 110, 120)
	local N = 3

	local function copies(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, Color3.fromRGB(80, 160, 255))
		local P = S.ground(G.pos(e))
		local from = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2)
		S.say(u.model, "STAMPA IN CORSO...", cW, 0.7)
		S.warn(P, 5, 0.9, c)
		local sh = {}
		for i = 1, N do
			local a = (i - 1) * math.pi * 2 / N
			local spot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5
			local look = G.flatDir(spot, P)
			local sheet = S.part({ size = Vector3.new(2.6, 4.2, 0.12), color = cW, mat = "Fabric", life = 2 })
			local fig = S.part({ size = Vector3.new(1, 2, 0.14), color = cG, life = 2 })
			local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, life = 2 })
			local s = { sheet = sheet, fig = fig, head = head, spot = spot, look = look, up = false }
			sh[i] = s
			G.after((i - 1) * 0.06, function()
				if not sheet.Parent then
					return
				end
				S.fly(sheet, from, spot + UP * 2.4, 0.45, 4, function()
					s.up = true
				end, 1)
			end, "stampante")
		end
		-- sagome in piedi: la figura grigia stampata sopra
		S.loop(function(dt, t)
			if not sh[1].sheet.Parent or t > 1.9 then
				return false
			end
			for i = 1, N do
				local s = sh[i]
				if s.up and s.sheet.Parent and not s.crumple then
					local cf = S.face(s.spot + UP * (2.4 + math.sin(t * 9 + i) * 0.1), s.look)
					s.sheet.CFrame = cf
					s.fig.CFrame = cf * CFrame.new(0, -0.5, -0.08)
					s.head.CFrame = cf * CFrame.new(0, 1, -0.1)
				elseif not s.crumple then
					s.fig.CFrame = s.sheet.CFrame * CFrame.new(0, -0.5, -0.08)
					s.head.CFrame = s.sheet.CFrame * CFrame.new(0, 1, -0.1)
				end
			end
			return true
		end, 2)
		G.after(0.6, function()
			S.show("label", P + UP * 7, { tx = "COPIA x3!", c = c, size = 1 })
		end, "stampante")
		-- si accartocciano e piombano sul nemico
		for i = 1, N do
			G.after(0.95 + (i - 1) * 0.13, function()
				local s = sh[i]
				if not (u.alive and s.sheet.Parent) then
					return
				end
				s.crumple = true
				S.remove(s.fig)
				S.remove(s.head)
				local p0 = s.sheet.Position
				S.anim(0.25, function(a)
					if s.sheet.Parent then
						s.sheet.Size = Vector3.new(2.6 - 1.4 * a, 4.2 - 3 * a, 0.12 + 1.1 * a)
						s.sheet.CFrame = CFrame.new(p0:Lerp(P + UP * 2, a * a)) * CFrame.Angles(a * 5, a * 3, 0)
					end
				end, function()
					S.remove(s.sheet)
					S.fx("pop", { c = cW, pos = P + UP * 2, r = 2 })
					S.hit(u, P, 5, 2.5 * k, { knock = 8, fx = item.fx, bag = w, stun = (i == N) and 0.6 or nil })
					if i == N then
						S.show("label", P + UP * 6, { tx = "CARTA STRACCIA!", c = cW, size = 1.2 })
						S.show("props", P + UP * 3, { c = cW, n = 8, mode = "burst", dur = 0.6 })
					end
				end)
			end, "stampante")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 or G.now() - (w.copiaT or -10) < 3.5 then
				return
			end
			w.copiaT = G.now()
			copies(ps, item, w)
		end,
	}
end
