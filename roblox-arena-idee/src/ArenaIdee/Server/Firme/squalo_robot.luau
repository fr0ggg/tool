-- SQUALO ROBOT (stella G, mount): carica e spara come sempre, ma ogni tanto si ferma e accende il SONAR:
-- tre anelli azzurri "PING... PING... PING!" si allargano finche' un mirino rosso aggancia il nemico
-- ("SONAR: TI HO TROVATO!"). Il portellone sul dorso si apre e partono tre siluri-giocattolo che volano ad
-- arco e piombano attorno a lui (tre cerchi d'avviso): "SPLASH!", tre colonne d'acqua lo fanno saltare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SONAR = Color3.fromRGB(80, 200, 255)
	local LOCK = Color3.fromRGB(255, 50, 50)
	local STEEL = Color3.fromRGB(150, 160, 170)

	local function salvo(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SONAR)
		me.busy = true
		S.hold(me, 2.6)
		me.facing = G.flatDir(me.pos, G.pos(t))
		-- sonar: tre ping
		for i = 0, 2 do
			G.after(i * 0.3, function()
				if me.alive then
					S.show("ring", G.pos(me), { c = c, r = 6 + i * 6, dur = 0.4 })
					S.show("label", G.pos(me) + UP * (4 + i * 0.5), { tx = (i == 2) and "PING!" or "PING...", c = c, size = 0.6 })
				end
			end, "sonar")
		end
		local hatch = S.lid(model, { size = Vector3.new(2.2, 0.3, 2.6), pos = Vector3.new(0, S.height(model) * 0.85, 0.5),
			hinge = Vector3.new(0, 0, 1.3), color = item.colors[1] or STEEL, mat = "DiamondPlate" })
		G.after(2.4, function()
			S.remove(hatch.part)
		end, "portellone")
		-- mirino agganciato: tre punti attorno al nemico
		G.after(0.6, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				me.busy = nil
				return
			end
			local P = S.ground(G.pos(t))
			local d = G.flatDir(me.pos, P)
			local spots = { P }
			for i = 1, 2 do
				local a = (i == 1) and 2.1 or -2.1
				spots[i + 1] = S.ground(P + CFrame.Angles(0, a, 0):VectorToWorldSpace(d) * 3.5)
			end
			S.say(model, "SONAR: TI HO TROVATO!", LOCK, 0.8)
			S.show("spot", P, { c = LOCK, r = 3, dur = 1 })
			hatch:open(0.25, 100)
			for i = 1, 3 do
				local Q = spots[i]
				S.warn(Q, 3, 0.9 + i * 0.12, LOCK)
				G.after((i - 1) * 0.12, function()
					if not (me.alive and model.Parent) then
						return
					end
					local tor = S.prop("missile", "torpedo", { item.colors[1] or STEEL, item.colors[2] or LOCK }, 1.6)
					S.remove(tor, 1.4)
					local from = G.pos(me) + UP * (S.height(model) + 1)
					S.fly(tor, from, Q + UP * 0.5, 0.85, 10, function()
						if not S.alive(rec) then
							S.remove(tor)
							return
						end
						S.fx("geyser", { pos = Q, r = 2.5, c = G.fxColor(item.fx, Color3.fromRGB(60, 140, 255)) })
						S.show("label", Q + UP * 4, { tx = "SPLASH!", c = SONAR, size = 0.9 })
						S.hit(me, Q, 3, 5 * k, { knock = 14, up = 22, fx = item.fx, bag = rec })
						S.remove(tor)
					end)
				end, "siluro")
			end
		end, "squalo")
		G.after(1.9, function()
			if model.Parent then
				hatch:close(0.25)
				S.say(model, "BZZT. FATTO.", STEEL, 0.6)
			end
			me.busy = nil
		end, "squalo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return salvo(me, t, rec)
				end,
			}
		end,
	}
end
