-- IDROGENO (stella G, bomba): il palloncino bianco e rosso con la "H" vola da solo fino al nemico e gli lega
-- il filo alla cintura: "LEGATO!", e piano piano lo tira su da terra. Intanto dalla tua mano parte una
-- scintilla che corre per terra e poi si arrampica lungo il filo (il cerchio arancione a terra e' l'avviso).
-- Quando arriva in cima: "FLAMB!", il palloncino diventa una palla di fuoco e lui ricade giu' bruciacchiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local SPARK = Color3.fromRGB(255, 240, 150)
	local STRING = Color3.fromRGB(240, 240, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, FIRE)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 6 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.front(u, 16))
				local balloon = S.model(item, { height = 2.6 * sz })
				S.remove(balloon, 2.6)
				local str = S.part({ size = Vector3.new(0.08, 0.08, 1), color = STRING, life = 2.6 })
				local bpos, tied = G.pos(u) + UP * 4, nil
				S.say(u.model, "SU, SU!", item.colors[1] or c, 0.6)
				S.show("glyphs", bpos, { tx = "H", c = STRING, n = 4 })
				S.loop(function(dt, t)
					if not (S.alive(rec) and balloon.Parent and str.Parent) then
						S.remove(str)
						return false
					end
					local low = (tied and tied.alive) and (G.pos(tied) + UP * 0.5) or (G.pos(u) + UP * 2.5)
					if t < 0.6 then
						bpos = (G.pos(u) + UP * 4):Lerp(P + UP * 9, S.ease.out(t / 0.6))
					else
						bpos = P + UP * (9 + math.sin(t * 3) * 0.3)
					end
					S.place(balloon, CFrame.new(bpos) * CFrame.Angles(0, t, math.sin(t * 2) * 0.1))
					str.Size = Vector3.new(0.08, 0.08, math.max(0.2, (bpos - low).Magnitude))
					str.CFrame = CFrame.lookAt((bpos + low) / 2, bpos)
					return true
				end, 2.6)
				G.after(0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, R, 1.1, c)
					local list = S.targets(u.team, P, 5)
					if list[1] then
						tied = list[1].u
						S.status(tied, "lift", 1.2, 1, u)
						G.knock(tied, UP * 25)
						S.show("label", tied, { tx = "LEGATO!", c = STRING, size = 0.9 })
					end
					-- la scintilla: per terra fino al nemico, poi su per il filo
					local sp = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SPARK, neon = true, life = 1.3 })
					local from = S.ground(G.pos(u)) + UP * 0.3
					S.anim(1.05, function(a)
						if not sp.Parent then
							return
						end
						if a < 0.5 then
							sp.Position = from:Lerp(P + UP * 0.3, a * 2)
						else
							local low = (tied and tied.alive) and (G.pos(tied) + UP * 0.5) or (P + UP * 0.3)
							sp.Position = low:Lerp(bpos, (a - 0.5) * 2)
						end
					end, function()
						S.remove(sp)
						S.remove(str)
						S.remove(balloon)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("boom", { c = c, pos = bpos, r = 5 * sz })
						S.show("label", bpos + UP * 3, { tx = "FLAMB!", c = SPARK, size = 1.5 })
						S.show("smoke", bpos, { c = Color3.fromRGB(80, 80, 80), n = 8, r = 3 })
						S.boom(u, P, R, 12 * k, { knock = 35, up = 8, burn = 1.5, fx = item.fx, bag = rec, c = c })
					end)
				end, "idrogeno lega")
			end, "idrogeno")
		end,
	}
end
