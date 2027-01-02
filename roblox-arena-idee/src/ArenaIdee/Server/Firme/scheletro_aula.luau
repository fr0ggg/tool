-- SCHELETRO DELLA SCUOLA (stella P, summon): il modellino di plastica dell'aula di scienze scende dal gancio
-- e abbraccia i nemici, come sempre. In piu' ogni tanto si fa la VISITA DI CONTROLLO da solo: tira fuori un
-- martelletto di gomma arancione e si picchietta il ginocchio, con il cartellino "ROTULA" come sui libri.
-- "TOC"... niente. "TOC... MMH?"... niente. Sotto il nemico si accende il cerchio: "TOC!" e scatta il
-- riflesso, un calcione esagerato: "BOING!". Poi batte i denti tutto contento: "CHE RIFLESSI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(245, 240, 220)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local TAPS = { { 0.35, "TOC" }, { 0.75, "TOC... MMH?" }, { 1.35, "TOC!" } }

	local function checkup(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or BONE
		local c = G.fxColor(item.fx, ORANGE)
		local h = S.height(model)
		local f = G.flatDir(me.pos, G.pos(t))
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-f.Z, 0, f.X)
		local L = 2.4
		S.hold(me, 2.2)
		S.say(model, "VISITA DI CONTROLLO!", cA, 0.6)
		local handle = S.part({ size = Vector3.new(0.25, 0.25, 2.2), color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = L })
		local head = S.part({ size = Vector3.new(1.2, 0.6, 0.6), color = ORANGE, life = L })
		local st = { swing = 0 }
		S.loop(function(dt, tt)
			if not (handle.Parent and model.Parent) then
				return false
			end
			local knee = me.pos - UP * (h * 0.2) + f * 0.9 + side * 0.4
			local grip = knee + side * 1.2 + UP * 1.5
			local hd = grip:Lerp(knee + f * 0.4, 0.3 + 0.7 * st.swing)
			handle.CFrame = CFrame.lookAt((grip + hd) / 2, hd)
			head.CFrame = CFrame.lookAt(hd, hd + f)
			return true
		end, L)
		S.show("label", me.pos + f * 1.5 + UP * 0.5, { tx = "ROTULA", c = cA, size = 0.5 })
		local P
		G.after(0.85, function()
			if t.alive and S.alive(rec) then
				P = S.ground(G.pos(t))
				S.warn(P, 3.6, 0.6, c)
			end
		end, "scheletro avviso")
		for i = 1, #TAPS do
			local tp = TAPS[i]
			G.after(tp[1], function()
				if not (model.Parent and S.alive(rec)) then
					return
				end
				S.anim(0.12, function(a)
					st.swing = math.sin(a * math.pi)
				end)
				S.say(model, tp[2], ORANGE, 0.4)
				if i == 1 then
					S.pose(model, "LegR", CFrame.Angles(-0.15, 0, 0), 0.08)
				elseif i == 3 then
					-- il riflesso: calcione esagerato
					G.after(0.1, function()
						if not (P and model.Parent and S.alive(rec)) then
							return
						end
						S.pose(model, "LegR", CFrame.Angles(-1.5, 0, 0), 0.08)
						S.show("label", P + UP * 5, { tx = "BOING!", c = ORANGE, size = 1.3 })
						S.hit(me, P, 3.6, 8 * k, { knock = 40, up = 22, fx = item.fx, bag = rec })
					end, "scheletro calcio")
				end
			end, "scheletro tap")
		end
		G.after(0.55, function()
			if model.Parent then
				S.pose(model, "LegR", CFrame.new(), 0.1)
			end
		end, "scheletro gamba")
		G.after(1.9, function()
			if not model.Parent then
				return
			end
			S.pose(model, "LegR", CFrame.new(), 0.2)
			S.pose(model, "Jaw", CFrame.Angles(0.4, 0, 0), 0.1)
			S.say(model, "CLAC CLAC! CHE RIFLESSI!", cA, 0.6)
			G.after(0.25, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.1)
				end
			end, "scheletro denti")
			S.fade(handle, 0.3)
			S.fade(head, 0.3)
		end, "scheletro fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 12,
				pause = 2.2,
				fn = function(me, t)
					return checkup(me, t, rec)
				end,
			}
		end,
	}
end
