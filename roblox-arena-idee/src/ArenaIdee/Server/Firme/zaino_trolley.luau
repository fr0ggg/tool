-- ZAINO TROLLEY (stella G, cavalcatura): il trolley carica come sempre, ma ogni tanto frena: "UN ATTIMO, I
-- LIBRI!". Dal cielo gli piovono dentro un libro dopo l'altro, il quaderno, l'atlante, il dizionario... e sopra
-- il peso sale: "5 KG... 20 KG... 50 KG... 100 KG!". Le rotelle si schiacciano: "ZAINO TROPPO PESANTE!". Poi fa
-- un ultimo saltello e ricade accanto al nemico con tutto quel peso (il cerchio e' l'avviso): "TUNF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOOKS = { Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 160, 90), Color3.fromRGB(250, 200, 50), Color3.fromRGB(90, 90, 200) }
	local KG = { "5 KG...", "20 KG...", "50 KG...", "100 KG!" }

	local function heavy(me, t, rec)
		local model = me.model
		if me.pesante or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local blue = item.colors[1] or Color3.fromRGB(40, 90, 210)
		local orange = item.colors[2] or Color3.fromRGB(255, 140, 30)
		local fxc = G.fxColor(item.fx, orange)
		me.pesante = true
		me.dash = nil
		S.hold(me, 2.8)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		me.facing = d
		local h0 = me.hover or 0
		S.say(model, "UN ATTIMO, I LIBRI!", orange, 0.7)
		-- i libri piovono dentro lo zaino, il peso sale
		for i = 1, 4 do
			G.after(0.1 + (i - 1) * 0.22, function()
				if not (me.alive and model.Parent) then
					return
				end
				local top = S.cf(model).Position + UP * (S.height(model) * 0.5)
				local book = S.part({ size = Vector3.new(1.4, 0.4, 1.9), color = BOOKS[i], life = 0.6 })
				local from = top + UP * 10 + side * ((i % 2 == 0) and 3 or -3)
				S.fly(book, from, top, 0.25, 1, function()
					S.remove(book)
					S.show("label", top + UP * (2 + i * 0.4), { tx = KG[i], c = (i == 4) and fxc or blue, size = 0.6 + i * 0.12 })
					local base = S.cf(model)
					S.anim(0.15, function(a)
						if model.Parent then
							S.place(model, base * CFrame.new(0, -0.15 * math.sin(a * math.pi), 0))
						end
					end)
				end, 1)
			end, "zaino libro")
		end
		local Lp = P - d * 2
		S.seq({
			{ 1.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "ZAINO TROPPO PESANTE!", fxc, 0.8)
				S.warn(Lp, 5, 0.95, fxc)
			end },
			{ 1.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- l'ultimo saltello, pesantissimo
				local from = me.pos
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = from:Lerp(Lp, a)
						me.hover = h0 + 6 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = h0
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", Lp + UP * 6, { tx = "TUNF!", c = blue, size = 1.4 })
					S.fx("quake", { pos = Lp, r = 5 })
					S.shake(Lp, 0.8)
					S.hit(me, Lp, 5, 10 * k, { knock = 26, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					-- i libri schizzano fuori dallo zaino
					for i = 1, 4 do
						local ang = i * math.pi / 2 + 0.4
						local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local book = S.part({ size = Vector3.new(1.4, 0.4, 1.9), color = BOOKS[i], life = 0.9 })
						S.fly(book, Lp + UP * 2, S.ground(Lp + out * 6) + UP * 0.2, 0.5, 3, function()
							S.fade(book, 0.2)
						end, 1)
					end
				end)
			end },
			{ 2.6, function()
				me.pesante = nil
				S.release(me)
				if me.alive and model.Parent then
					S.say(model, "COMPITI LEGGERI, PER FAVORE!", blue, 0.7)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 2, next = G.now() + 0.3, fn = function(me, t)
				return heavy(me, t, rec)
			end }
		end,
	}
end
