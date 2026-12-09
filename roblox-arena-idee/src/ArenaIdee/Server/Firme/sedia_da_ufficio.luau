-- SEDIA DA UFFICIO (stella J, mount): sfreccia sulle rotelle travolgendo chi trova, come sempre. Ogni
-- tanto pero' si ferma, gira su se stessa sempre piu' veloce e tira la leva del gas: "PSSSHHH...".
-- Il PISTONE si carica come una molla e "SBONG!": la sedia schizza in aria girando e ricade di peso
-- sul nemico (la sua ombra a terra e' l'avviso). Le cinque rotelle saltano via e lei fa un'ultima
-- girandola: "RIUNIONE FINITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local GAS = Color3.fromRGB(220, 230, 240)

	local function launch(me, t, rec)
		if me.pistone or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[3] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
		me.pistone = true
		S.hold(me, 2.8)
		local O = me.pos
		local d0 = me.facing or Vector3.new(0, 0, -1)
		-- gira sempre piu' forte e scarica il gas
		local piston = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.7, 0.7) * sz, color = cS, mat = "Metal", life = 3 })
		S.say(me.model, "PSSSHHH...", GAS, 0.8)
		S.show("smoke", O + UP, { c = GAS, n = 5, r = 1.5 })
		local spinAng = 0
		S.anim(0.8, function(a, dt)
			if not me.alive then
				return
			end
			spinAng = spinAng + dt * (4 + a * 26)
			me.facing = CFrame.Angles(0, spinAng, 0):VectorToWorldSpace(d0)
			me.hover = -0.4 * a
			if piston.Parent then
				piston.CFrame = CFrame.new(me.pos + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		local P
		G.after(0.6, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			S.warn(P, 4 * sz, 1, c)
			S.show("count", me, { n = 2, tx = "SBONG!", c = cS })
		end, "sedia mira")
		G.after(0.85, function()
			if not (me.alive and S.alive(rec) and P) then
				return
			end
			S.show("label", O + UP * 6, { tx = "SBONG!", c = cS, size = 1.2 })
			S.fx("jump", { c = GAS, pos = O })
			S.fade(piston, 0.3)
			local from = me.pos
			S.anim(0.75, function(a, dt)
				if not me.alive then
					return
				end
				me.pos = from:Lerp(P, a)
				me.hover = 14 * 4 * a * (1 - a)
				spinAng = spinAng + dt * 18
				me.facing = CFrame.Angles(0, spinAng, 0):VectorToWorldSpace(d0)
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = 0
				S.show("label", P + UP * 6, { tx = "PATAPUM!", c = BLACK, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.7)
				S.hit(me, P, 4 * sz, 9 * k, { knock = 14, up = 12, stun = 0.6, fx = item.fx, bag = rec })
				S.show("props", P + UP, { mode = "cyl", c = BLACK, c2 = cS, n = 5, size = 0.6 })
				S.warn(P, 6 * sz, 0.6, c)
				S.anim(0.6, function(a, dt)
					if me.alive then
						spinAng = spinAng + dt * 22
						me.facing = CFrame.Angles(0, spinAng, 0):VectorToWorldSpace(d0)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.say(me.model, "RIUNIONE FINITA!", cS, 0.9)
					S.fx("swing", { arc = 360, c = cS, model = me.model, n = 1, reach = 6 * sz, spin = true })
					S.hit(me, P, 6 * sz, 4 * k, { knock = 34, fx = item.fx, bag = rec })
				end)
			end)
		end, "sedia salto")
		G.after(2.9, function()
			me.pistone = nil
		end, "sedia fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 32,
				pause = 2.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return launch(me, t, rec)
				end,
			}
		end,
	}
end
