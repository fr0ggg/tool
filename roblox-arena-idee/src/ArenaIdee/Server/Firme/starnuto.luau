-- STARNUTO (stella C, arma di forza): le folate normali restano. Al primo uso e poi ogni 3, lo STARNUTONE:
-- una piuma ti spunta davanti al naso e ti fa il solletico ("AH..." "AAH..." "AAAH...", i fumetti
-- crescono) mentre davanti a te si accendono tre cerchi a ventaglio. Poi "ETCIU!": chi e' nel cono vola via
-- confuso fra goccioline verdi, e quattro fazzoletti bianchi volano in aria e scendono piano ondeggiando.
-- Sopra i nemici colpiti spunta un educato "SALUTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DROP = Color3.fromRGB(190, 255, 170)
	local TISSUE = Color3.fromRGB(250, 250, 255)
	local FEATHER = Color3.fromRGB(255, 240, 200)

	local function sneeze(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DROP)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local dir = S.dir(u, ps.aim)
		local range = 15 * sz
		-- 1) la piuma che fa il solletico
		local feather = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.5, 1.8), color = FEATHER, life = 1.1 })
		S.anim(0.9, function(a)
			if feather.Parent and u.alive and u.root then
				local p = u.root.Position + UP * 1.9 + dir * 1.4
				feather.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(math.sin(a * 40) * 0.5, 0, math.sin(a * 25) * 0.4)
			end
		end, function()
			S.remove(feather)
		end)
		local words = { "AH...", "AAH...", "AAAH..." }
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.3, function()
					if u.alive then
						S.say(u.model, words[i], c, 0.3)
					end
				end },
			})
		end
		for i = 1, 3 do
			S.warn(S.ground(G.pos(u) + dir * (i * range / 3.5)), 1.5 + i * 1.3, 0.6, c)
		end
		S.seq({
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				local from = u.root.Position
				local side = Vector3.new(-dir.Z, 0, dir.X)
				S.show("label", from + UP * 4 + dir * 2, { tx = "ETCIU!", c = c })
				S.fx("cone", { c = c, dir = dir, from = from, range = range })
				S.shake(from, 0.6)
				local list = G.targets(u.team, from, range)
				S.cone(u, from, dir, range, 70, 6 * k, { knock = 75, fx = item.fx, bag = w })
				local cosA = math.cos(math.rad(35))
				for i = 1, #list do
					local t = list[i].u
					if G.flatDir(from, G.pos(t)):Dot(dir) >= cosA or list[i].d < 2 then
						S.status(t, "confuse", 1.5, 1, u)
						S.seq({
							{ 0.5, function()
								if t.alive then
									S.say(G.pos(t) + UP * 3, "SALUTE!", TISSUE, 0.8)
								end
							end },
						})
					end
				end
				-- goccioline
				for i = 1, 8 do
					local d = (dir + side * ((i - 4.5) * 0.12)).Unit
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = c, transp = 0.2, life = 0.6 })
					S.fly(drop, from + UP * 1.5, S.ground(from + d * range * (0.5 + (i % 3) * 0.2)), 0.45, 1.5, function()
						S.remove(drop)
					end)
				end
				-- fazzoletti che volano e scendono ondeggiando
				for i = 1, 4 do
					local tissue = S.part({ size = Vector3.new(1.2, 0.05, 1.2), color = TISSUE, mat = "Fabric", life = 2.6 })
					local start = from + UP * 1.5
					local top = from + dir * (3 + i * 2) + side * ((i - 2.5) * 2) + UP * 6
					local land = S.ground(top)
					S.anim(2.4, function(a)
						if tissue.Parent then
							local p
							if a < 0.25 then
								p = start:Lerp(top, a / 0.25)
							else
								local b = (a - 0.25) / 0.75
								p = top:Lerp(land + UP * 0.1, b) + side * math.sin(b * math.pi * 4) * 1.2
							end
							tissue.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(a * 20) * 0.5, a * 6, math.cos(a * 17) * 0.5)
						end
					end, function()
						S.fade(tissue, 0.3)
					end)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return sneeze(ps, item, w)
		end,
	}
end
