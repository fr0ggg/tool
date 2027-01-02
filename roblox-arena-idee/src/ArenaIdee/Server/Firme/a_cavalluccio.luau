-- A CAVALLUCCIO (stella O, mount): l'amico che corre travolgendo tutti resta. Ogni tanto pero' si ferma
-- davanti al nemico, si china e alza le braccia: "SALTA SU!". Lo carica IN SPALLA per forza (il cerchio e'
-- l'avviso) e parte al trotto sul posto, "HOP! HOP!", facendolo sobbalzare a ogni saltello, poi grida
-- "IIIH-HAA!" e lo scarica giu' con una capriola: "PATAPUM!". Si spolvera le mani: "PROSSIMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 110, 220)
	local GOLD = Color3.fromRGB(255, 210, 70)

	local function carry(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local h = S.height(model)
		-- si china con le braccia in alto
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-160), 0, 0), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.3)
		S.say(model, "SALTA SU!", cB, 0.7)
		S.warn(P, 4, 0.6, c)
		-- la sella: un cuscino a righe che compare sulle spalle dell'amico
		local pad = S.part({ size = Vector3.new(2.4, 0.5, 1.4), color = c, mat = "Fabric", life = 2.8 })
		local st = { bob = 0, on = true }
		S.loop(function(dt, tt)
			if not (st.on and model.Parent and pad.Parent) then
				return false
			end
			pad.CFrame = S.cf(model) * CFrame.new(0, h * 0.5 + 0.4 + st.bob, 0)
			return tt < 2.8
		end, 2.8)
		local function trot(at, word, dmg, up, knock, r)
			G.after(at, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = word, c = c, size = (dmg > 4) and 1.3 or 0.8 })
				S.show("smoke", P, { c = Color3.fromRGB(210, 190, 160), n = 3 })
				S.pose(model, "LegL", CFrame.Angles(math.rad(-40), 0, 0), 0.12)
				S.pose(model, "LegR", CFrame.Angles(math.rad(30), 0, 0), 0.12)
				G.after(0.15, function()
					if model.Parent then
						S.pose(model, "LegL", CFrame.new(), 0.12)
						S.pose(model, "LegR", CFrame.new(), 0.12)
					end
				end, "cavalluccio passo")
				S.anim(0.3, function(a)
					st.bob = math.sin(a * math.pi) * 0.8
				end)
				S.hit(me, P, r, dmg * k, { knock = knock, up = up, stun = (dmg <= 4) and 0.5 or nil, fx = item.fx, bag = rec })
			end, "cavalluccio trotto")
		end
		trot(0.6, "IN SPALLA!", 3, 16, 0, 4)
		G.after(0.65, function()
			S.warn(P, 4, 0.55, c)
		end, "cavalluccio avviso")
		trot(1.2, "HOP!", 2, 12, 0, 4)
		G.after(1.25, function()
			S.warn(P, 5, 0.85, c)
			S.say(model, "IIIH-HAA!", cB, 0.7)
		end, "cavalluccio avviso")
		trot(2.1, "PATAPUM!", 7, 10, 18, 5)
		G.after(2.2, function()
			if model.Parent then
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				S.say(model, "PROSSIMO!", cB, 0.6)
			end
			S.fade(pad, 0.4)
			st.on = false
		end, "cavalluccio fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 13,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return carry(me, t, rec)
				end,
			}
		end,
	}
end
