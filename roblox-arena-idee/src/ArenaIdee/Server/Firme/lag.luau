-- LAG (stella D, potere): l'aura normale resta (tutti attorno vanno a scatti). In piu' sopra i nemici
-- vicini compare una rotella di caricamento che gira a scatti e la scritta "PING 999": il punto dove
-- si trovano viene "salvato". Tre volte il loro cerchio lampeggia (avviso) e il gioco salta un
-- fotogramma: chi e' ancora li' si blocca a meta' passo, prende un colpetto e fa due passi indietro.
-- Finale "RICONNESSO!": ultimo strappo e vengono risucchiati di colpo al punto salvato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local GREY = Color3.fromRGB(175, 175, 185)

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	-- rotella di caricamento: 6 pallini attorno alla testa che girano a scatti
	local function wheel(o, c)
		local dots = {}
		for i = 1, 6 do
			dots[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = c, neon = true, transp = (i - 1) * 0.14, life = 4.4 })
		end
		S.anim(4.1, function(a)
			if not (o.alive and dots[1].Parent) then
				return
			end
			local p = G.pos(o) + UP * 4.2
			local step = math.floor(a * 30)
			for i = 1, 6 do
				local ang = (i + step) * math.pi / 3
				dots[i].CFrame = CFrame.new(p + Vector3.new(math.cos(ang) * 1.2, 0, math.sin(ang) * 1.2))
			end
		end, function()
			for i = 1, 6 do
				S.remove(dots[i])
			end
		end)
	end

	local function lag(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local r = 18 * math.clamp(item.size or 1, 0.8, 1.6)
		local list = S.targets(u.team, G.pos(u), r)
		local vic = {}
		for i = 1, math.min(#list, 3) do
			local o = list[i].u
			vic[i] = { o = o, save = S.ground(G.pos(o)) }
			wheel(o, c)
			S.show("label", o, { tx = "PING 999", c = c })
			S.show("glitch", o, { c = c, dur = 0.6 })
		end
		S.say(u.model, "CONNESSIONE...", GREY, 1.2)
		if #vic == 0 then
			return
		end
		-- 4 salti di fotogramma (l'ultimo e' la riconnessione)
		for n = 1, 4 do
			local t0 = 0.3 + (n - 1) * 0.85
			local last = n == 4
			S.seq({
				{ t0, function()
					for i = 1, #vic do
						local v = vic[i]
						if v.o.alive then
							v.at = S.ground(G.pos(v.o))
							S.warn(v.at, 3.5, 0.6, c)
						else
							v.at = nil
						end
					end
					if last then
						S.say(u.model, "RICONNESSIONE...", GREY, 0.8)
					end
				end },
				{ t0 + 0.6, function()
					if not u.alive then
						return
					end
					for i = 1, #vic do
						local v = vic[i]
						if v.at and v.o.alive and near(v.o, v.at, 3.5) then
							local p = G.pos(v.o)
							S.hitOne(u, v.o, (last and 7 or 4) * k, { knock = 0, fx = item.fx, bag = bag })
							S.show("glitch", v.o, { c = c, dur = 0.3 })
							local back = G.flatDir(p, v.save)
							if last then
								-- risucchiato al punto salvato
								local d = Vector3.new(v.save.X - p.X, 0, v.save.Z - p.Z)
								G.knock(v.o, d * 2.4 + UP * 20)
								S.show("label", v.save + UP * 4, { tx = "RICONNESSO!", c = GREY })
								S.fx("blink", { c = c, from = p, to = v.save })
							else
								S.status(v.o, "freeze", 0.3, 1, u)
								G.knock(v.o, back * 28 + UP * 6)
								S.show("label", v.o, { tx = "LAG!", c = c })
							end
						end
					end
				end },
			})
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			lag(ps, item)
		end,
	}
end
