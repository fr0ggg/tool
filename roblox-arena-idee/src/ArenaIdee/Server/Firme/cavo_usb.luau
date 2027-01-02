-- CAVO USB (stella O, melee): il doppio schiocco del cavetto resta. Al primo colpo e poi ogni quattro sotto
-- il nemico si apre una PORTA USB gigante e dall'alto scende la spina appesa al suo cavo (il cerchio e'
-- l'avviso). Primo tentativo: "TONK! NON ENTRA!". La gira... "TONK!! NEMMENO COSI'!". La rigira com'era
-- all'inizio... "CLIC! ENTRATA!": parte la scossa di ricarica e il nemico salta via: "CARICA 100%!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local ZAP = Color3.fromRGB(120, 220, 255)

	local function plugIn(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.usbT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or BLACK
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, ZAP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local F = S.face(P, d)
		local L = 3.2
		local rim = S.part({ size = Vector3.new(4.4, 0.3, 2.4), cf = F * CFrame.new(0, 0.15, 0), color = cS, mat = "Metal", life = L })
		local hole = S.part({ size = Vector3.new(3.6, 0.32, 1.6), cf = F * CFrame.new(0, 0.17, 0), color = BLACK, life = L })
		local tab = S.part({ size = Vector3.new(3.4, 0.36, 0.6), color = cS, mat = "Metal", life = L })
		local shell = S.part({ size = Vector3.new(3.4, 2.2, 1.4), color = cS, mat = "Metal", life = L })
		local tongue = S.part({ size = Vector3.new(3, 2, 0.5), color = BLACK, life = L })
		local grip = S.part({ size = Vector3.new(3.9, 2.6, 2), color = cG, life = L })
		local cable = S.part({ size = Vector3.new(0.6, 14, 0.6), color = cG, life = L })
		local st = { h = 14, yaw = 0 }
		S.loop(function()
			if not shell.Parent then
				return false
			end
			-- il dentino nella porta sta da un lato: la spina entra solo col dentino dall'altra parte
			tab.CFrame = F * CFrame.new(0, 0.35, 0.45)
			local B = F * CFrame.new(0, st.h, 0) * CFrame.Angles(0, st.yaw, 0)
			shell.CFrame = B * CFrame.new(0, 1.1, 0)
			tongue.CFrame = B * CFrame.new(0, 1.2, -0.4)
			grip.CFrame = B * CFrame.new(0, 3.5, 0)
			cable.CFrame = B * CFrame.new(0, 11.8, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.h = 14 - 6 * S.ease.out(a)
		end)
		local tries = {
			{ 0.75, "TONK! NON ENTRA!", 3, 3, 4 },
			{ 1.55, "TONK!! NEMMENO COSI'!", 3, 3, 4 },
			{ 2.4, "CLIC! ENTRATA!", 4.5, 10, 20 },
		}
		for i = 1, 3 do
			local tr = tries[i]
			S.seq({
				{ tr[1] - 0.6, function()
					if u.alive and shell.Parent then
						S.warn(P, tr[3], 0.6, c)
					end
				end },
				{ tr[1], function()
					if not (u.alive and shell.Parent) then
						return
					end
					local last = i == 3
					S.anim(0.1, function(a)
						st.h = 8 - (last and 7.8 or 6.6) * a
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * (6 + i), { tx = tr[2], c = last and c or cS, size = last and 1.3 or 0.9 })
						if last then
							S.fx("bolt", { c = c, from = P + UP * 14, to = P })
							S.show("meter", P + UP * 4, { tx = "CARICA", c = c, dur = 0.6 })
							S.hit(u, P, tr[3], tr[4] * k, { knock = tr[5], up = 8, stun = 0.8, fx = item.fx, bag = bag })
							return
						end
						S.shake(P, 0.3)
						S.hit(u, P, tr[3], tr[4] * k, { knock = tr[5], stun = 0.3, fx = item.fx, bag = bag })
						S.anim(0.25, function(a)
							st.h = 1.4 + 6.6 * S.ease.out(a)
						end, function()
							local y0 = st.yaw
							S.say(grip, (i == 1) and "GIRA..." or "...E RIGIRA", cS, 0.5)
							S.anim(0.25, function(a)
								st.yaw = y0 + math.pi * a
							end)
						end)
					end)
				end },
			})
		end
		S.seq({
			{ 2.9, function()
				S.say(P + UP * 9, "CARICA 100%!", c, 0.6)
			end },
			{ 3.0, function()
				S.fade(grip, 0.2)
				S.fade(shell, 0.2)
				S.fade(cable, 0.2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.usbT or 0) then
				return
			end
			plugIn(ps, item, w)
		end,
	}
end
